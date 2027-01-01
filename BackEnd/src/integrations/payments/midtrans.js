import { createHash, timingSafeEqual } from 'node:crypto';
import { AppError } from '../../middlewares/errorHandler.js';

function getBaseUrl(environment) {
  return environment === 'production'
    ? 'https://app.midtrans.com'
    : 'https://app.sandbox.midtrans.com';
}

export function isMidtransConfigured(config) {
  return Boolean(
    config?.integrations?.paymentProvider === 'midtrans' &&
    config.integrations.midtransServerKey &&
    config.integrations.midtransNotificationSecret
  );
}

export function isMidtransRuntimeReady(config) {
  return isMidtransConfigured(config) && (
    !config?.isProduction || config.integrations.midtransEnvironment === 'production'
  );
}

function formatWibTimestamp(date) {
  const wib = new Date(date.getTime() + (7 * 60 * 60 * 1000));
  const twoDigits = (value) => String(value).padStart(2, '0');
  return `${wib.getUTCFullYear()}-${twoDigits(wib.getUTCMonth() + 1)}-${twoDigits(wib.getUTCDate())} ${twoDigits(wib.getUTCHours())}:${twoDigits(wib.getUTCMinutes())}:${twoDigits(wib.getUTCSeconds())} +0700`;
}

export async function createMidtransCheckout({ config, orderId, amount, itemDetails = [] }) {
  const integration = config?.integrations;
  if (!isMidtransRuntimeReady(config)) {
    throw new AppError(503, 'PAYMENT_PROVIDER_NOT_CONFIGURED', 'Penyedia pembayaran belum dikonfigurasi untuk lingkungan ini.');
  }
  if (!Number.isSafeInteger(amount) || amount < 1) {
    throw new AppError(422, 'PAYMENT_AMOUNT_INVALID', 'Nominal pembayaran tidak valid.');
  }

  const controller = new AbortController();
  const paymentStartedAt = new Date();
  const paymentExpiresAt = new Date(paymentStartedAt.getTime() + 5 * 60 * 1000);
  const timeout = setTimeout(() => controller.abort(), 12_000);
  try {
    const headers = {
      Authorization: `Basic ${Buffer.from(`${integration.midtransServerKey}:`).toString('base64')}`,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    };
    if (integration.midtransNotificationUrl) {
      headers['X-Override-Notification'] = integration.midtransNotificationUrl;
    }
    const response = await fetch(`${getBaseUrl(integration.midtransEnvironment)}/snap/v1/transactions`, {
      method: 'POST',
      signal: controller.signal,
      headers,
      body: JSON.stringify({
        transaction_details: { order_id: orderId, gross_amount: amount },
        item_details: itemDetails.slice(0, 100),
        enabled_payments: ['other_qris'],
        expiry: {
          start_time: formatWibTimestamp(paymentStartedAt),
          unit: 'minutes',
          duration: 5,
        },
        page_expiry: { unit: 'minutes', duration: 5 },
      }),
    });
    const result = await response.json().catch(() => ({}));
    if (!response.ok || typeof result.token !== 'string' || typeof result.redirect_url !== 'string') {
      throw new AppError(502, 'PAYMENT_PROVIDER_ERROR', 'Gateway belum dapat membuat halaman pembayaran.');
    }
    return { token: result.token, redirectUrl: result.redirect_url, expiresAt: paymentExpiresAt };
  } catch (error) {
    if (error instanceof AppError) throw error;
    throw new AppError(502, 'PAYMENT_PROVIDER_UNAVAILABLE', 'Gateway pembayaran tidak dapat dihubungi.');
  } finally {
    clearTimeout(timeout);
  }
}

export function verifyMidtransNotification({ config, notification }) {
  const secret = config?.integrations?.midtransNotificationSecret;
  if (!secret || !notification || typeof notification !== 'object') return null;
  const { order_id: orderId, status_code: statusCode, gross_amount: grossAmount, signature_key: signature } = notification;
  if ([orderId, statusCode, grossAmount, signature].some((value) => typeof value !== 'string' || !value)) {
    return null;
  }
  const expected = createHash('sha512')
    .update(`${orderId}${statusCode}${grossAmount}${secret}`)
    .digest();
  let received;
  try {
    received = Buffer.from(signature, 'hex');
  } catch {
    return null;
  }
  if (received.length !== expected.length || !timingSafeEqual(received, expected)) return null;

  const status = notification.transaction_status;
  const amount = Number(grossAmount);
  if (!Number.isFinite(amount) || amount <= 0 || !Number.isSafeInteger(Math.round(amount))) return null;
  const paymentType = typeof notification.payment_type === 'string'
    ? notification.payment_type
    : null;
  if (['settlement', 'capture'].includes(status) && statusCode === '200' && (!notification.fraud_status || notification.fraud_status === 'accept')) {
    return { orderId, status: 'PAID', amount, paymentType };
  }
  if (status === 'pending') return { orderId, status: 'PENDING', amount, paymentType };
  if (status === 'cancel') return { orderId, status: 'CANCELLED', amount, paymentType };
  if (status === 'expire') return { orderId, status: 'EXPIRED', amount, paymentType };
  if (status === 'deny') return { orderId, status: 'DENIED', amount, paymentType };
  if (status === 'refund') return { orderId, status: 'REFUNDED', amount, paymentType };
  if (status === 'partial_refund') return { orderId, status: 'PARTIALLY_REFUNDED', amount, paymentType };
  return null;
}
