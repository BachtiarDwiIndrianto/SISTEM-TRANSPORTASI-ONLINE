const COMPANY_RATE = 0.15;

export function eligibleDriverFare(serviceCode, fareSnapshot = {}) {
  if (['FOOD', 'DELIVERY'].includes(serviceCode)) {
    return Math.max(0, Math.round(Number(fareSnapshot.deliveryFare ?? 0)));
  }
  const gross = fareSnapshot.grossTotal ?? fareSnapshot.totalFare ?? 0;
  return Math.max(0, Math.round(Number(gross)));
}

export async function finalizeDriverEarning(connection, orderId) {
  const [[row]] = await connection.execute(
    `SELECT o.service_code, o.status AS order_status, o.fare_snapshot,
            p.status AS payment_status, p.amount AS payment_amount
       FROM orders o JOIN payments p ON p.order_id = o.id
      WHERE o.id = $1 FOR UPDATE OF o, p`,
    [orderId]
  );
  if (!row || !['COMPLETED', 'DELIVERED'].includes(row.order_status) || row.payment_status !== 'PAID') {
    return false;
  }
  const snapshot = typeof row.fare_snapshot === 'string'
    ? JSON.parse(row.fare_snapshot)
    : row.fare_snapshot ?? {};
  const payable = Math.round(Number(snapshot.payableTotal ?? snapshot.totalFare ?? 0));
  if (!Number.isSafeInteger(payable) || payable < 0 || Number(row.payment_amount) < payable) return false;
  const eligibleFare = eligibleDriverFare(row.service_code, snapshot);
  if (!Number.isSafeInteger(eligibleFare) || eligibleFare < 1) return false;
  const companyCommission = Math.round(eligibleFare * COMPANY_RATE);
  const driverNet = eligibleFare - companyCommission;
  const [updated] = await connection.execute(
    `UPDATE driver_earnings SET amount = $1, status = 'CONFIRMED'
      WHERE order_id = $2 AND status <> 'CONFIRMED'`,
    [driverNet, orderId]
  );
  return updated.length > 0;
}
