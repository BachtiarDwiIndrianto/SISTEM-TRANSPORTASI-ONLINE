import { randomUUID } from 'node:crypto';
import pg from 'pg';
import { signHs256Jwt } from '../utils/jwt.js';
import { createPrivateDocumentStorage } from '../integrations/storage/privateDocumentStorage.js';

const pool = new pg.Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 5432),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});
const client = await pool.connect();
const fixture = randomUUID();
let customerId;
let customerPublicId;
let driverUserId;
let driverPublicId;
let driverId;
let orderId;
let customerSession;
let driverSession;
let photoRef;

function token({ role, clientType, subject, sessionId }) {
  return signHs256Jwt({ sub: subject, role, clientType, accountStatus: 'ACTIVE', sid: sessionId }, process.env.JWT_ACCESS_SECRET, { expiresInSeconds: 300 });
}

try {
  await client.query('BEGIN');
  const customer = await client.query(
    `INSERT INTO users (name, email, password_hash, role, account_status)
     VALUES ($1, $2, 'smoke-test-only', 'customer', 'ACTIVE') RETURNING id, public_id`,
    ['Delivery Proof Smoke Customer', `proof-customer-${fixture}@example.invalid`]
  );
  customerId = customer.rows[0].id;
  customerPublicId = customer.rows[0].public_id;
  const driverUser = await client.query(
    `INSERT INTO users (name, email, password_hash, role, account_status)
     VALUES ($1, $2, 'smoke-test-only', 'driver', 'ACTIVE') RETURNING id, public_id`,
    ['Delivery Proof Smoke Driver', `proof-driver-${fixture}@example.invalid`]
  );
  driverUserId = driverUser.rows[0].id;
  driverPublicId = driverUser.rows[0].public_id;
  const driver = await client.query(
    `INSERT INTO drivers (user_id, verification_status, availability_status)
     VALUES ($1, 'APPROVED', 'ONLINE') RETURNING id`, [driverUserId]
  );
  driverId = driver.rows[0].id;
  const order = await client.query(
    `INSERT INTO orders (public_id, customer_id, driver_id, service_code, status, idempotency_key)
     VALUES ($1, $2, $3, 'DELIVERY', 'IN_TRANSIT', $4) RETURNING id`,
    [`SMOKE-${fixture.slice(0, 12)}`, customerId, driverId, `proof-smoke-${fixture}`]
  );
  orderId = order.rows[0].id;
  await client.query(
    `INSERT INTO shipment_details (order_id, recipient_name, item_description)
     VALUES ($1, 'Smoke Recipient', 'Disposable photo upload test')`, [orderId]
  );
  customerSession = randomUUID();
  driverSession = randomUUID();
  await client.query(
    `INSERT INTO user_sessions (id, user_id, client_type, refresh_token_hash, refresh_token_lookup, expires_at)
     VALUES ($1, $2, 'CUSTOMER_APP', 'smoke-test', repeat('a', 64), NOW() + INTERVAL '5 minutes'),
            ($3, $4, 'DRIVER_APP', 'smoke-test', repeat('b', 64), NOW() + INTERVAL '5 minutes')`,
    [customerSession, customerId, driverSession, driverUserId]
  );
  await client.query('COMMIT');

  const orderPath = `http://127.0.0.1:3000/api/v1/orders/${orderId}/shipment-proof`;
  const image = Buffer.from([0xff, 0xd8, 0xff, 0x00, 0x01]);
  const driverToken = token({ role: 'driver', clientType: 'DRIVER_APP', subject: String(driverPublicId), sessionId: driverSession });
  const customerToken = token({ role: 'customer', clientType: 'CUSTOMER_APP', subject: String(customerPublicId), sessionId: customerSession });
  const uploaded = await fetch(orderPath, {
    method: 'POST',
    headers: { Authorization: `Bearer ${driverToken}`, 'X-Client-Type': 'DRIVER_APP', 'Content-Type': 'application/json' },
    body: JSON.stringify({ fileBase64: image.toString('base64'), mimeType: 'image/jpeg' }),
  });
  if (!uploaded.ok) {
    const failure = await uploaded.json().catch(() => ({}));
    throw new Error(`Upload endpoint returned ${uploaded.status} (${failure.error?.code ?? 'HTTP_ERROR'}): ${failure.error?.message ?? 'no message'}`);
  }
  const uploadedBody = await uploaded.json();
  const reference = await client.query('SELECT photo_ref FROM shipment_details WHERE order_id = $1', [orderId]);
  photoRef = reference.rows[0]?.photo_ref;
  const downloaded = await fetch(orderPath, { headers: { Authorization: `Bearer ${customerToken}`, 'X-Client-Type': 'CUSTOMER_APP' } });
  const received = Buffer.from(await downloaded.arrayBuffer());
  if (!downloaded.ok || !received.equals(image)) throw new Error(`Customer read endpoint returned ${downloaded.status} or different bytes.`);
  console.info(JSON.stringify({ uploadStatus: uploaded.status, customerReadStatus: downloaded.status, bytesMatch: true, photoStatus: uploadedBody.data?.photoStatus }));
} catch (error) {
  await client.query('ROLLBACK').catch(() => {});
  console.error(`Live delivery proof smoke test failed: ${error.message}`);
  process.exitCode = 1;
} finally {
  if (orderId) {
    try {
      await client.query('DELETE FROM shipment_details WHERE order_id = $1', [orderId]);
      await client.query('DELETE FROM orders WHERE id = $1', [orderId]);
    } catch { process.exitCode = 1; }
  }
  if (customerSession || driverSession) {
    try { await client.query('DELETE FROM user_sessions WHERE id = ANY($1::uuid[])', [[customerSession, driverSession].filter(Boolean)]); } catch { process.exitCode = 1; }
  }
  if (driverId) {
    try { await client.query('DELETE FROM drivers WHERE id = $1', [driverId]); } catch { process.exitCode = 1; }
  }
  for (const userId of [customerId, driverUserId].filter(Boolean)) {
    try { await client.query('DELETE FROM users WHERE id = $1', [userId]); } catch { process.exitCode = 1; }
  }
  if (photoRef) {
    const storage = createPrivateDocumentStorage({ localStorageDir: '/var/lib/ojek-private' });
    await storage.deletePrivateObject(photoRef).catch(() => { process.exitCode = 1; });
  }
  client.release();
  await pool.end();
}
