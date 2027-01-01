import { AppError } from '../../middlewares/errorHandler.js';

const API_ROOT = 'https://api.twilio.com/2010-04-01/Accounts';

function toE164Indonesia(identifier) {
  const value = String(identifier ?? '').trim();
  if (value.startsWith('+')) return value;
  const digits = value.replace(/\D/g, '');
  if (digits.startsWith('0')) return `+62${digits.slice(1)}`;
  if (digits.startsWith('62')) return `+${digits}`;
  return `+${digits}`;
}

export function createTwilioOtpProvider({
  accountSid,
  authToken,
  fromNumber,
  messagingServiceSid,
  fetchImpl = fetch,
}) {
  const configured = Boolean(
    accountSid && authToken && (fromNumber || messagingServiceSid),
  );

  function assertSms({ channel }) {
    if (!configured) {
      throw new AppError(503, 'OTP_PROVIDER_NOT_CONFIGURED', 'Penyedia OTP belum dikonfigurasi.');
    }
    if (channel !== 'SMS') {
      throw new AppError(503, 'OTP_CHANNEL_NOT_CONFIGURED', 'Pengiriman OTP email belum dikonfigurasi.');
    }
  }

  return Object.freeze({
    getDescriptor: () => Object.freeze({
      name: 'otp',
      provider: 'twilio',
      active: configured,
      isStub: false,
      gate: 'TD-08',
      statusLabel: configured ? 'Twilio SMS aktif' : 'Kredensial Twilio belum lengkap',
    }),
    sendOtp: async ({ identifier, channel, code, purpose }) => {
      assertSms({ channel });
      const recipient = toE164Indonesia(identifier);
      if (!/^\+[1-9]\d{7,14}$/.test(recipient)) {
        throw new AppError(422, 'OTP_PHONE_INVALID', 'Nomor tujuan OTP tidak dapat diproses.');
      }

      const body = new URLSearchParams({
        To: recipient,
        Body: `Kode verifikasi OJEK ONLINE Anda ${code}. Berlaku 5 menit. Jangan berikan kode ini kepada siapa pun.`,
      });
      if (messagingServiceSid) body.set('MessagingServiceSid', messagingServiceSid);
      else body.set('From', fromNumber);

      const authorization = Buffer.from(`${accountSid}:${authToken}`).toString('base64');
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), 10_000);
      try {
        const response = await fetchImpl(
          `${API_ROOT}/${encodeURIComponent(accountSid)}/Messages.json`,
          {
            method: 'POST',
            headers: {
              Authorization: `Basic ${authorization}`,
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body.toString(),
            signal: controller.signal,
          },
        );
        if (!response.ok) {
          throw new AppError(502, 'OTP_DELIVERY_FAILED', 'OTP tidak berhasil dikirim. Periksa nomor atau konfigurasi pengirim.');
        }
        return { accepted: true, purpose };
      } catch (error) {
        if (error instanceof AppError) throw error;
        throw new AppError(502, 'OTP_DELIVERY_UNAVAILABLE', 'Layanan OTP tidak dapat dihubungi. Coba lagi sebentar.');
      } finally {
        clearTimeout(timeout);
      }
    },
  });
}
