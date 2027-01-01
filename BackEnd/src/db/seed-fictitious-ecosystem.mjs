import 'dotenv/config';
import pg from 'pg';
import argon2 from 'argon2';
import { randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';

const BATCH = 'operational-dataset-v2';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL, ssl: { rejectUnauthorized: false } });
const customers = [
  ['Alya Maharani', 'P', 'alya.maharani'], ['Fajar Ramadhan', 'L', 'fajar.ramadhan'],
  ['Nisa Oktaviani', 'P', 'nisa.oktaviani'], ['Rizky Firmansyah', 'L', 'rizky.firmansyah'],
  ['Putri Lestari', 'P', 'putri.lestari'], ['Dimas Aditya', 'L', 'dimas.aditya'],
  ['Siti Rahmawati', 'P', 'siti.rahmawati'], ['Bagas Pratama', 'L', 'bagas.pratama'],
  ['Citra Ayuningtyas', 'P', 'citra.ayuningtyas'], ['Andi Saputra', 'L', 'andi.saputra'],
  ['Dewi Kartika', 'P', 'dewi.kartika'], ['Raka Wibowo', 'L', 'raka.wibowo'],
];
const driverProfiles = [
  ['Arif Setiawan', 'L', 'arif.setiawan', 'MOTOR', 'Honda Vario 125', 'B 0000 FKT'],
  ['Maya Puspitasari', 'P', 'maya.puspitasari', 'MOTOR', 'Yamaha Fazzio', 'B 0000 FKU'],
  ['Yoga Pranata', 'L', 'yoga.pranata', 'MOBIL', 'Toyota Avanza', 'B 0000 FKV'],
  ['Intan Permatasari', 'P', 'intan.permatasari', 'MOTOR', 'Honda Scoopy', 'B 0000 FKW'],
  ['Rendi Kurnia', 'L', 'rendi.kurnia', 'MOBIL', 'Daihatsu Xenia', 'B 0000 FKX'],
  ['Salsa Amelia', 'P', 'salsa.amelia', 'MOTOR', 'Yamaha Gear', 'B 0000 FKY'],
  ['Bima Nugraha', 'L', 'bima.nugraha', 'MOBIL', 'Suzuki Ertiga', 'B 0000 FKZ'],
  ['Laras Wulandari', 'P', 'laras.wulandari', 'MOTOR', 'Honda Beat', 'B 0000 FLA'],
];
const merchantProfiles = [
  { name: 'Dapur Senja Kemang', category: 'Masakan Nusantara', address: 'Koridor Kemang, Jakarta Selatan', lat: -6.2608, lng: 106.8132, opens: '09:00', closes: '21:30', menus: [['Nasi Ayam Bakar', 32000], ['Soto Betawi', 38000], ['Es Teh Serai', 12000]] },
  { name: 'Roti Pagi Cikini', category: 'Bakery & Kopi', address: 'Area Cikini Raya, Jakarta Pusat', lat: -6.1965, lng: 106.8388, opens: '06:30', closes: '20:00', menus: [['Roti Srikaya', 18000], ['Roti Keju', 22000], ['Kopi Susu Aren', 24000]] },
  { name: 'Sambal Ibu Menteng', category: 'Masakan Rumahan', address: 'Kawasan Menteng, Jakarta Pusat', lat: -6.1911, lng: 106.8326, opens: '10:00', closes: '21:00', menus: [['Ayam Woku', 36000], ['Nasi Cumi Hitam', 41000], ['Sayur Asem', 16000]] },
  { name: 'Warung Betawi Haji Umar', category: 'Masakan Betawi', address: 'Jl. Tebet Barat Dalam, Jakarta Selatan', lat: -6.2306, lng: 106.8514, opens: '08:00', closes: '20:30', menus: [['Nasi Uduk Komplit', 28000], ['Soto Betawi Daging', 42000], ['Es Selendang Mayang', 15000]] },
  { name: 'Kopi Sudut Sudirman', category: 'Kopi & Camilan', address: 'Jl. Karet Pasar Baru Timur, Jakarta Pusat', lat: -6.2118, lng: 106.8221, opens: '07:00', closes: '22:00', menus: [['Kopi Susu Gula Aren', 26000], ['Americano', 22000], ['Roti Pisang Cokelat', 20000]] },
  { name: 'Pawon Minang Setiabudi', category: 'Masakan Padang', address: 'Jl. Setiabudi Tengah, Jakarta Selatan', lat: -6.2141, lng: 106.8312, opens: '09:00', closes: '21:00', menus: [['Nasi Rendang', 38000], ['Nasi Ayam Pop', 35000], ['Teh Talua', 18000]] },
];
const routes = [
  { pickup: [-6.2088, 106.8456], drop: [-6.2146, 106.8294], a: 'Stasiun Gondangdia', b: 'Taman Ismail Marzuki' },
  { pickup: [-6.2297, 106.7994], drop: [-6.2608, 106.8132], a: 'Blok M Plaza', b: 'Kawasan Kemang' },
  { pickup: [-6.1751, 106.8650], drop: [-6.1965, 106.8388], a: 'Mall Kelapa Gading', b: 'Cikini Raya' },
  { pickup: [-6.1865, 106.8229], drop: [-6.2088, 106.8456], a: 'Bundaran HI', b: 'Stasiun Gondangdia' },
  { pickup: [-6.2441, 106.8008], drop: [-6.2297, 106.7994], a: 'Panglima Polim', b: 'Blok M' },
  { pickup: [-6.2146, 106.8294], drop: [-6.1865, 106.8229], a: 'Taman Ismail Marzuki', b: 'Menteng' },
];

async function seed() {
  const counts = { users: 0, drivers: 0, merchants: 0, menus: 0, orders: 0, payments: 0, promos: 0, walletTransactions: 0 };
  await pool.query(await readFile(new URL('./fictitious-seed-schema.sql', import.meta.url), 'utf8'));
  await pool.query('BEGIN');
  try {
    await pool.query("SELECT pg_advisory_xact_lock(hashtext($1))", [BATCH]);
    const passwordHash = await argon2.hash('OjekKota!2026');
    const userByEmail = new Map();
    const ensureUser = async (name, gender, handle, role, phoneNumber) => {
      const email = `${handle}@example.com`;
      let { rows } = await pool.query('SELECT id FROM users WHERE email=$1', [email]);
      if (!rows[0]) {
        ({ rows } = await pool.query(`INSERT INTO users (public_id,name,phone,email,gender,password_hash,role,account_status,phone_verified_at,email_verified_at)
          VALUES ($1,$2,$3,$4,$5,$6,$7,'ACTIVE',NOW(),NOW()) RETURNING id`, [randomUUID(), name, phoneNumber, email, gender, passwordHash, role]));
        counts.users++;
      }
      userByEmail.set(email, rows[0].id);
      return rows[0].id;
    };

    const customerIds = [];
    for (let i = 0; i < customers.length; i++) customerIds.push(await ensureUser(...customers[i], 'customer', `+628000001${String(i + 1).padStart(2, '0')}`));
    const driverIds = [];
    for (let i = 0; i < driverProfiles.length; i++) {
      const [name, gender, handle, vehicleType, model, plate] = driverProfiles[i];
      const userId = await ensureUser(name, gender, handle, 'driver', `+628000002${String(i + 1).padStart(2, '0')}`);
      let { rows } = await pool.query(`INSERT INTO drivers (user_id,verification_status,availability_status,profile_image_url)
        VALUES ($1,'APPROVED',$2,$3) ON CONFLICT (user_id) DO UPDATE SET availability_status=EXCLUDED.availability_status,profile_image_url=EXCLUDED.profile_image_url RETURNING id`,
        [userId, i % 3 === 0 ? 'ONLINE' : 'OFFLINE', `https://images.example.com/profiles/driver-${i + 1}.svg`]);
      const driverId = rows[0].id;
      driverIds.push(driverId);
      counts.drivers++;
      await pool.query(`INSERT INTO vehicles (driver_id,vehicle_type,brand_model,plate_number,stnk_number,is_primary)
        SELECT $1,$2,$3,$4,$5,TRUE WHERE NOT EXISTS (SELECT 1 FROM vehicles WHERE driver_id=$1 AND is_primary=TRUE)`,
        [driverId, vehicleType, model, plate, `SYN-${BATCH}-${i + 1}`]);
    }

    const addresses = [
      ['Rumah', 'Kawasan Tebet, Jakarta Selatan', -6.2297, 106.8456],
      ['Kantor', 'Koridor Sudirman, Jakarta Pusat', -6.2088, 106.8456],
    ];
    for (const userId of customerIds) for (const [label, address, lat, lng] of addresses) {
      await pool.query(`INSERT INTO saved_addresses (user_id,label,address_line,latitude,longitude,is_favorite)
        SELECT $1::bigint,$2::varchar(80),$3::varchar(255),$4::numeric,$5::numeric,$6::boolean
        WHERE NOT EXISTS (SELECT 1 FROM saved_addresses WHERE user_id=$1::bigint AND label=$2::varchar(80) AND address_line=$3::varchar(255))`,
        [userId, label, address, lat, lng, label === 'Rumah']);
    }

    const merchantIds = [];
    const menuIds = [];
    for (const merchant of merchantProfiles) {
      let { rows } = await pool.query('SELECT id FROM merchants WHERE name=$1 AND seed_batch=$2 LIMIT 1', [merchant.name, BATCH]);
      if (!rows[0]) ({ rows } = await pool.query(`INSERT INTO merchants (name,latitude,longitude,is_active_for_new_orders,category,address,opens_at,closes_at,seed_batch)
        VALUES ($1,$2,$3,TRUE,$4,$5,$6,$7,$8) RETURNING id`,
        [merchant.name, merchant.lat, merchant.lng, merchant.category, merchant.address, merchant.opens, merchant.closes, BATCH]));
      const merchantId = rows[0].id;
      merchantIds.push(merchantId);
      if (rows[0]) counts.merchants++;
      for (const [name, price] of merchant.menus) {
        let menu = await pool.query('SELECT id FROM menu_items WHERE merchant_id=$1 AND name=$2 LIMIT 1', [merchantId, name]);
        if (!menu.rows[0]) { menu = await pool.query('INSERT INTO menu_items (merchant_id,name,price,is_available) VALUES ($1,$2,$3,TRUE) RETURNING id', [merchantId,name,price]); counts.menus++; }
        menuIds.push({ id: menu.rows[0].id, merchantId, name, price });
      }
    }

    const promoDefs = [
      ['JALANHEMAT', 'Potongan Perjalanan', 'DISCOUNT', 5000, 20000, ['OJEK','MOBIL']],
      ['MAKANSORE', 'Hemat Menu Pilihan', 'PERCENT', 10, 30000, ['FOOD']],
      ['KIRIMRAPI', 'Potongan Kirim', 'DISCOUNT', 7000, 25000, ['DELIVERY']],
    ];
    const promoIds = [];
    for (const [code,title,type,value,minimum,services] of promoDefs) {
      const { rows } = await pool.query(`INSERT INTO promos (code,title,terms,starts_at,ends_at,is_active,discount_type,discount_value,minimum_order,usage_limit,service_codes,seed_batch)
        VALUES ($1,$2,'Berlaku sesuai layanan, minimum transaksi, dan kuota.',NOW()-INTERVAL '30 days',NOW()+INTERVAL '30 days',TRUE,$3,$4,$5,100,$6,$7)
        ON CONFLICT (code) DO UPDATE SET title=CASE WHEN promos.seed_batch=$7 THEN EXCLUDED.title ELSE promos.title END
        RETURNING id,seed_batch`, [code,title,type,value,minimum,services,BATCH]);
      promoIds.push(rows[0]?.seed_batch === BATCH ? rows[0].id : null);
      if (rows[0]?.seed_batch === BATCH) counts.promos++;
    }

    const walletIds = [];
    for (const userId of customerIds) {
      const { rows } = await pool.query(`INSERT INTO customer_wallets (user_id,balance)
        VALUES ($1,0) ON CONFLICT (user_id) DO UPDATE SET user_id=EXCLUDED.user_id RETURNING id`, [userId]);
      walletIds.push(rows[0].id);
      const reference = `${BATCH}:opening:${userId}`;
      const existing = await pool.query('SELECT 1 FROM wallet_transactions WHERE reference=$1', [reference]);
      if (!existing.rowCount) {
        await pool.query(`INSERT INTO wallet_transactions (wallet_id,reference,transaction_type,amount,balance_after)
          VALUES ($1,$2,'TOP_UP',500000,500000)`, [rows[0].id, reference]);
        await pool.query('UPDATE customer_wallets SET balance=500000 WHERE id=$1', [rows[0].id]);
        counts.walletTransactions++;
      }
    }

    const serviceNames = ['OJEK','MOBIL','FOOD','DELIVERY'];
    const paymentMethods = ['CASH','MIDTRANS','MIDTRANS','WALLET'];
    let orderSequence = 1;
    for (const serviceCode of serviceNames) for (let i = 0; i < 10; i++, orderSequence++) {
      const customerId = customerIds[(i + serviceNames.indexOf(serviceCode)) % customerIds.length];
      const driverId = i === 5 ? null : driverIds[(i + serviceNames.indexOf(serviceCode)) % driverIds.length];
      const route = routes[(orderSequence - 1) % routes.length];
      const merchantIndex = i % merchantIds.length;
      const foodItem = menuIds[merchantIndex * 3 + (i % 3)];
      const serviceStatus = i === 2 ? 'CANCELLED' : i === 5 ? 'NO_DRIVER' : serviceCode === 'FOOD' ? (i === 4 ? 'IN_TRANSIT' : 'DELIVERED') : serviceCode === 'DELIVERY' ? (i === 4 ? 'PICKED_UP' : 'DELIVERED') : 'COMPLETED';
      const completed = ['COMPLETED','DELIVERED'].includes(serviceStatus);
      const baseFare = serviceCode === 'MOBIL' ? 24000 + i * 2500 : 12000 + i * 1800;
      const subtotal = serviceCode === 'FOOD' ? foodItem.price * (1 + i % 2) : 0;
      const deliveryFare = serviceCode === 'FOOD' || serviceCode === 'DELIVERY' ? 19000 + i * 3000 : 0;
      const discount = i !== 1 ? 0 : serviceCode === 'FOOD'
        ? ((subtotal + deliveryFare >= 30000) ? Math.round((subtotal + deliveryFare) * 0.1) : 0)
        : serviceCode === 'DELIVERY' ? (deliveryFare >= 25000 ? 7000 : 0)
        : (baseFare >= 20000 ? 5000 : 0);
      const totalFare = (serviceCode === 'FOOD' ? subtotal + deliveryFare : serviceCode === 'DELIVERY' ? deliveryFare : baseFare) - discount;
      const paymentMethod = paymentMethods[(i + serviceNames.indexOf(serviceCode)) % paymentMethods.length];
      const paymentStatus = completed ? 'PAID' : 'PENDING';
      const createdAt = new Date(Date.now() - (1 + ((orderSequence * 7) % 42)) * 86400000 - (7 + ((orderSequence * 3) % 14)) * 3600000);
      const seedKey = `${BATCH}:order:${String(orderSequence).padStart(3,'0')}`;
      const details = serviceCode === 'FOOD' ? { merchantId: merchantIds[merchantIndex], merchantName: merchantProfiles[merchantIndex].name, subtotal, items: [{ menuItemId: foodItem.id, name: foodItem.name, quantity: 1 + i % 2, unitPrice: foodItem.price }] } : serviceCode === 'DELIVERY' ? { recipientName: 'Penerima Paket', recipientPhone: '+62800000999', itemDescription: 'Paket dokumen dan kebutuhan ringan', weightKg: 1.25 + i * 0.25 } : null;
      const fare = { currency: 'IDR', serviceCode, totalFare, grossTotal: totalFare + discount, deliveryFare: deliveryFare || undefined, discount, subtotal, distanceMeters: 2800 + i * 900 };
      let { rows } = await pool.query(`INSERT INTO orders (public_id,customer_id,driver_id,service_code,pickup_lat,pickup_lng,dropoff_lat,dropoff_lng,status,version,payment_status,fare_snapshot,service_details,idempotency_key,created_at)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,1,$10,$11::jsonb,$12::jsonb,$13,$14)
        ON CONFLICT (idempotency_key) DO UPDATE SET status=EXCLUDED.status,payment_status=EXCLUDED.payment_status,fare_snapshot=EXCLUDED.fare_snapshot,service_details=EXCLUDED.service_details
        RETURNING id`, [`ORD-2026-${String(orderSequence).padStart(6,'0')}`,customerId,driverId,serviceCode,route.pickup[0],route.pickup[1],route.drop[0],route.drop[1],serviceStatus,paymentStatus,JSON.stringify(fare),details ? JSON.stringify(details) : null,seedKey,createdAt]);
      const orderId = rows[0].id;
      counts.orders++;
      await pool.query(`INSERT INTO payments (order_id,method,payment_type,status,amount,confirmed_at,is_simulated)
        VALUES ($1,$2,$3,$4,$5,$6,TRUE) ON CONFLICT (order_id) DO UPDATE SET method=EXCLUDED.method,payment_type=EXCLUDED.payment_type,status=EXCLUDED.status,amount=EXCLUDED.amount,confirmed_at=EXCLUDED.confirmed_at,is_simulated=TRUE`,
        [orderId,paymentMethod,paymentMethod === 'MIDTRANS' ? (i % 2 ? 'GOPAY' : 'QRIS') : null,paymentStatus,totalFare,completed ? createdAt : null]);
      counts.payments++;
      await pool.query(`INSERT INTO order_status_history (order_id,from_status,to_status,actor_role,note,created_at)
        SELECT $1,NULL,$2,'system','Riwayat dataset operasional terstruktur.',$3 WHERE NOT EXISTS (SELECT 1 FROM order_status_history WHERE order_id=$1 AND from_status IS NULL)`, [orderId,serviceStatus,createdAt]);
      if (serviceCode === 'FOOD' && !await pool.query('SELECT 1 FROM food_order_items WHERE order_id=$1 LIMIT 1',[orderId]).then(r=>r.rowCount)) {
        await pool.query('INSERT INTO food_order_items (order_id,menu_item_id,quantity) VALUES ($1,$2,$3)',[orderId,foodItem.id,1+i%2]);
      }
      if (serviceCode === 'DELIVERY') await pool.query(`INSERT INTO shipment_details (order_id,recipient_name,recipient_phone,item_description,weight_kg,length_cm,width_cm,height_cm,handover_name,handover_at)
        VALUES ($1,'Penerima Paket','+62800000999','Paket dokumen dan kebutuhan ringan',$2,28,20,12,$3,$4)
        ON CONFLICT (order_id) DO UPDATE SET item_description=EXCLUDED.item_description`,[orderId,1.25+i*0.25,'Penerima',completed?createdAt:null]);
      if (i === 1 && promoIds[serviceNames.indexOf(serviceCode)] && discount > 0) await pool.query(`INSERT INTO promo_redemptions (promo_id,order_id,user_id,amount) VALUES ($1,$2,$3,$4) ON CONFLICT (order_id) DO NOTHING`,[promoIds[serviceNames.indexOf(serviceCode)],orderId,customerId,discount]);
      if (paymentMethod === 'WALLET' && completed) {
        const walletId = walletIds[customerIds.indexOf(customerId)];
        const reference = `${BATCH}:wallet-order:${orderSequence}`;
        const existing = await pool.query('SELECT 1 FROM wallet_transactions WHERE reference=$1',[reference]);
        if (!existing.rowCount) {
          const bal = await pool.query('SELECT balance FROM customer_wallets WHERE id=$1 FOR UPDATE',[walletId]);
          const next = Number(bal.rows[0].balance) - totalFare;
          if (next >= 0) {
            await pool.query(`INSERT INTO wallet_transactions (wallet_id,order_id,reference,transaction_type,amount,balance_after) VALUES ($1,$2,$3,'PAYMENT',$4,$5)`,[walletId,orderId,reference,totalFare,next]);
            await pool.query('UPDATE customer_wallets SET balance=$1,updated_at=NOW() WHERE id=$2',[next,walletId]);
            counts.walletTransactions++;
          }
        }
      }
    }

    // Wallet balance is reconciled from its ledger, preserving all pre-existing accounts.
    await pool.query(`UPDATE customer_wallets w SET balance=COALESCE((SELECT SUM(CASE WHEN transaction_type IN ('TOP_UP','REFUND') THEN amount ELSE -amount END) FROM wallet_transactions t WHERE t.wallet_id=w.id),0),updated_at=NOW()
      FROM users u WHERE w.user_id=u.id AND u.email LIKE '%@example.com'`);
    const validation = await pool.query(`SELECT COUNT(*) FILTER (WHERE o.customer_id IS NULL) AS orphan_customer,
      COUNT(*) FILTER (WHERE p.order_id IS NULL) AS missing_payment,
      COUNT(*) FILTER (WHERE p.amount IS DISTINCT FROM (o.fare_snapshot->>'totalFare')::numeric) AS payment_mismatch
      FROM orders o LEFT JOIN payments p ON p.order_id=o.id WHERE o.idempotency_key LIKE $1`, [`${BATCH}:order:%`]);
    if (Number(validation.rows[0].orphan_customer) || Number(validation.rows[0].missing_payment) || Number(validation.rows[0].payment_mismatch)) throw new Error(`Seed integrity validation failed: ${JSON.stringify(validation.rows[0])}`);
    await pool.query('CALL analytics.refresh_order_daily(CURRENT_DATE - 42, CURRENT_DATE)');
    await pool.query('COMMIT');
    console.log(JSON.stringify({ batch: BATCH, processed: counts, integrity: validation.rows[0], credentials: 'Fictional accounts use a shared classroom password defined in this seed script.' }));
  } catch (error) {
    await pool.query('ROLLBACK');
    throw error;
  }
}

try { await seed(); } catch (error) { console.error('Operational dataset seed failed:', error.stack ?? error.message); process.exitCode = 1; } finally { await pool.end(); }
