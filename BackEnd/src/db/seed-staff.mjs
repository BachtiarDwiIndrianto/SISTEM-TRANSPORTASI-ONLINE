import 'dotenv/config';
import pg from 'pg';
import argon2 from 'argon2';
import { randomUUID } from 'node:crypto';

const { Pool } = pg;
const url = (process.env.DATABASE_URL ?? '').replace(/^"|"$/g, '');
if (!url) {
  console.error('ERROR: DATABASE_URL tidak ditemukan di .env');
  process.exit(1);
}

const pool = new Pool({ connectionString: url, ssl: { rejectUnauthorized: false } });

const staff = [
  {
    name: 'Nadia Putri Anggraini',
    phone: '081280001122',
    email: 'nadia.admin@example.com',
    gender: 'P',
    password: 'Admin2026!',
    role: 'admin',
  },
  {
    name: 'Bagas Prakoso', 
    phone: '081280003344',
    email: 'bagas.manager@example.com',
    gender: 'L',
    password: 'Manager2026!',
    role: 'manager',
  },
];

try {
  console.log('\nMembuat akun Admin dan Manager di Supabase...\n');

  for (const data of staff) {
    const { rows: existing } = await pool.query(
      'SELECT id, email, phone FROM users WHERE phone = $1 OR email = $2 LIMIT 1',
      [data.phone, data.email]
    );

    if (existing.length > 0) {
      console.log(`Sudah ada: ${data.name} (${data.email}), dilewati.`);
      continue;
    }

    const passwordHash = await argon2.hash(data.password);
    const publicId = randomUUID();

    const { rows } = await pool.query(
      `INSERT INTO users
        (public_id, name, phone, email, gender, password_hash, role, account_status,
         phone_verified_at, email_verified_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 'ACTIVE', NOW(), NOW())
       RETURNING public_id, name, phone, email, role, account_status`,
      [publicId, data.name, data.phone, data.email, data.gender, passwordHash, data.role]
    );

    const user = rows[0];
    console.log(`Dibuat : ${user.name} (${user.role})`);
    console.log(`  ID   : ${user.public_id}`);
    console.log(`  HP   : ${user.phone}`);
    console.log(`  Email: ${user.email}`);
    console.log(`  Login: ${user.email} / ${data.password}`);
  }

  console.log('\nSelesai.\n');
} catch (error) {
  console.error('GAGAL membuat akun staf:', error.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
