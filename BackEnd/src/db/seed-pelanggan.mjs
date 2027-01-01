import 'dotenv/config';
import pg from 'pg';
import argon2 from 'argon2';
import { randomUUID } from 'node:crypto';

const { Pool } = pg;
const url = (process.env.DATABASE_URL ?? '').replace(/^"|"$/g, '');
if (!url) { console.error('ERROR: DATABASE_URL tidak ditemukan di .env'); process.exit(1); }

const pool = new Pool({ connectionString: url, ssl: { rejectUnauthorized: false } });

// ============================================================
// Data akun pelanggan yang akan dibuat
// ============================================================
const pelanggan = [
  {
    name: 'Nadia Pratama',
    phone: '081288402190',
    email: 'nadia.pratama@example.com',
    gender: 'P',
    password: 'password123',
  },
  {
    name: 'Budi Santoso',
    phone: '081234567890',
    email: 'budi.santoso@example.com',
    gender: 'L',
    password: 'password123',
  },
  {
    name: 'Siti Rahayu',
    phone: '085678901234',
    email: 'siti.rahayu@example.com',
    gender: 'P',
    password: 'password123',
  },
];
// ============================================================

try {
  console.log('\nMembuat akun pelanggan di Supabase...\n');

  for (const data of pelanggan) {
    // Cek apakah sudah ada
    const { rows: existing } = await pool.query(
      'SELECT id, email, phone FROM users WHERE phone = $1 OR email = $2 LIMIT 1',
      [data.phone, data.email]
    );

    if (existing.length > 0) {
      console.log(`⚠  Sudah ada: ${data.name} (${data.email}) — dilewati.`);
      continue;
    }

    const passwordHash = await argon2.hash(data.password);
    const publicId = randomUUID();

    const { rows } = await pool.query(
      `INSERT INTO users
        (public_id, name, phone, email, gender, password_hash, role, account_status,
         phone_verified_at, email_verified_at)
       VALUES ($1, $2, $3, $4, $5, $6, 'customer', 'ACTIVE', NOW(), NOW())
       RETURNING id, public_id, name, phone, email, role, account_status`,
      [publicId, data.name, data.phone, data.email, data.gender, passwordHash]
    );

    const user = rows[0];
    console.log(`✓  Dibuat : ${user.name}`);
    console.log(`   ID     : ${user.public_id}`);
    console.log(`   Phone  : ${user.phone}`);
    console.log(`   Email  : ${user.email}`);
    console.log(`   Login  : ${data.email} / ${data.password}`);
    console.log('');
  }

  console.log('Selesai.\n');
} catch (err) {
  console.error('ERROR:', err.message);
  process.exit(1);
} finally {
  await pool.end();
}
