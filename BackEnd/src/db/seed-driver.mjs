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

const drivers = [
  {
    name: 'Raka Wijaya',
    phone: '081311223344',
    email: 'raka.driver@example.com',
    gender: 'L',
    password: 'password123',
    verificationStatus: 'APPROVED',
    availabilityStatus: 'OFFLINE',
    vehicle: {
      vehicleType: 'MOTOR',
      brandModel: 'Honda Beat Street',
      plateNumber: 'B 4512 KJM',
      stnkNumber: 'STNK-OJEK-001',
    },
    documents: ['KTP', 'SIM', 'STNK'],
  },
  {
    name: 'Deni Kurniawan',
    phone: '081355667788',
    email: 'deni.driver@example.com',
    gender: 'L',
    password: 'password123',
    verificationStatus: 'APPROVED', 
    availabilityStatus: 'OFFLINE',
    vehicle: {
      vehicleType: 'MOBIL',
      brandModel: 'Toyota Avanza',
      plateNumber: 'B 1928 XYZ',
      stnkNumber: 'STNK-MOBIL-002',
    },
    documents: ['KTP', 'SIM', 'STNK'],
  },
  {
    name: 'Tono Saputra',
    phone: '081399001122',
    email: 'tono.driver@example.com',
    gender: 'L',
    password: 'password123',
    verificationStatus: 'PENDING',
    availabilityStatus: 'OFFLINE',
    vehicle: null,
    documents: [],
  },
  {
    name: 'Ahmad Fauzi Nugroho',
    phone: '081290548713',
    email: 'ahmad.fauzi.nugroho@example.com',
    gender: 'L',
    password: 'Mitra2026!',
    verificationStatus: 'APPROVED',
    availabilityStatus: 'OFFLINE',
    vehicle: {
      vehicleType: 'MOTOR',
      brandModel: 'Honda Vario 125',
      plateNumber: 'B 3271 PDR',
      stnkNumber: 'STNK-OJEK-004',
    },
    documents: ['KTP', 'SIM', 'STNK'],
  },
];

try {
  console.log('\nMembuat akun driver di Supabase...\n');

  for (const data of drivers) {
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

    const { rows: userRows } = await pool.query(
      `INSERT INTO users
        (public_id, name, phone, email, gender, password_hash, role, account_status,
         phone_verified_at, email_verified_at)
       VALUES ($1, $2, $3, $4, $5, $6, 'driver', 'ACTIVE', NOW(), NOW())
       RETURNING id, public_id, name, phone, email, role, account_status`,
      [publicId, data.name, data.phone, data.email, data.gender, passwordHash]
    );
    const user = userRows[0];

    const { rows: driverRows } = await pool.query(
      `INSERT INTO drivers (user_id, verification_status, availability_status)
       VALUES ($1, $2, $3)
       RETURNING id`,
      [user.id, data.verificationStatus, data.availabilityStatus]
    );
    const driverId = driverRows[0].id;

    for (const docType of data.documents) {
      await pool.query(
        `INSERT INTO driver_documents (driver_id, document_type, status, storage_ref)
         VALUES ($1, $2, 'APPROVED', $3)
         ON CONFLICT (driver_id, document_type) DO NOTHING`,
        [driverId, docType, `local_private/seed/${user.public_id}/${docType.toLowerCase()}`]
      );
    }

    if (data.vehicle) {
      await pool.query(
        `INSERT INTO vehicles (driver_id, vehicle_type, brand_model, plate_number, stnk_number, is_primary)
         VALUES ($1, $2, $3, $4, $5, TRUE)`,
        [
          driverId,
          data.vehicle.vehicleType,
          data.vehicle.brandModel,
          data.vehicle.plateNumber,
          data.vehicle.stnkNumber,
        ]
      );
    }

    await pool.query(
      `INSERT INTO notifications (user_id, type, title, body, payload)
       VALUES ($1, $2, $3, $4, $5::jsonb)`,
      [
        user.id,
        data.verificationStatus === 'APPROVED' ? 'DRIVER_APPROVED' : 'DRIVER_REGISTERED',
        data.verificationStatus === 'APPROVED'
          ? 'Akun mitra terverifikasi'
          : 'Lengkapi data mitra',
        data.verificationStatus === 'APPROVED'
          ? 'Akun dan kendaraan Anda siap digunakan untuk menerima pesanan.'
          : 'Silakan lengkapi dokumen KTP, SIM, STNK, dan data kendaraan Anda.',
        JSON.stringify({ verificationStatus: data.verificationStatus }),
      ]
    );

    console.log(`Dibuat : ${user.name} (${data.verificationStatus})`);
    console.log(`  ID   : ${user.public_id}`);
    console.log(`  HP   : ${user.phone}`);
    console.log(`  Email: ${user.email}`);
    console.log(`  Login: ${data.email} / ${data.password}`);
    console.log('');
  }

  console.log('Selesai.\n');
} catch (err) {
  console.error('ERROR:', err.message);
  process.exit(1);
} finally {
  await pool.end();
}
