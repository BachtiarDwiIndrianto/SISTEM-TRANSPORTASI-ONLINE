import { AppError } from '../middlewares/errorHandler.js';

export async function getUserId(db, auth) {
  const [rows] = await db.query(
    'SELECT id FROM users WHERE public_id = $1 LIMIT 1',
    [auth?.userId]
  );
  if (!rows[0]) {
    throw new AppError(404, 'USER_NOT_FOUND', 'Akun pengguna tidak ditemukan.');
  }
  return rows[0].id;
}

export async function getDriverRecord(db, auth) {
  if (auth?.driverId) {
    const [rows] = await db.query(
      'SELECT id, verification_status, availability_status FROM drivers WHERE id = $1 LIMIT 1',
      [auth.driverId]
    );
    if (rows[0]) return rows[0];
  }
  const userId = await getUserId(db, auth);
  const [rows] = await db.query(
    'SELECT id, verification_status, availability_status FROM drivers WHERE user_id = $1 LIMIT 1',
    [userId]
  );
  if (!rows[0]) {
    throw new AppError(404, 'DRIVER_PROFILE_NOT_FOUND', 'Profil driver tidak ditemukan.');
  }
  return rows[0];
}
