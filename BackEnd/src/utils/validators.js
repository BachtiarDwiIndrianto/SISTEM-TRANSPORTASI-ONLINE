import {
  ALLOWED_DOCUMENT_MIME_TYPES,
  DOCUMENT_TYPES,
  MAX_DOCUMENT_FILE_SIZE_BYTES,
  PAYMENT_METHODS,
  SERVICE_CODES,
} from '../config/constants.js';

const POSITIVE_INT_REGEX = /^[1-9]\d*$/;
const E164_PHONE_REGEX = /^\+?[1-9]\d{7,14}$/;
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const ISO_UTC_REGEX = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,3})?Z$/;

export function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

export function validatePositiveIntParam(paramName = 'id') {
  return (params) => {
    const raw = params?.[paramName];
    if (typeof raw !== 'string' || !POSITIVE_INT_REGEX.test(raw)) {
      return {
        valid: false,
        errors: [
          {
            field: paramName,
            message: `${paramName} harus berupa bilangan bulat positif.`,
          },
        ],
      };
    }
    return { valid: true, value: params };
  };
}

export function validatePaginationAndSort({
  allowedSortBy = [],
  allowedStatuses = [],
  requireDateRange = false,
  allowServiceCode = false,
} = {}) {
  const sortSet = new Set(allowedSortBy);
  const statusSet = new Set(allowedStatuses);
  const serviceSet = new Set(SERVICE_CODES);

  return (query = {}) => {
    const errors = [];
    const normalized = { ...query };

    if (query.page !== undefined) {
      const page = Number(query.page);
      if (!Number.isInteger(page) || page < 1) {
        errors.push({ field: 'page', message: 'page harus berupa bilangan bulat >= 1.' });
      } else {
        normalized.page = page;
      }
    } else {
      normalized.page = 1;
    }

    if (query.limit !== undefined) {
      const limit = Number(query.limit);
      if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
        errors.push({ field: 'limit', message: 'limit harus di antara 1 sampai 100.' });
      } else {
        normalized.limit = limit;
      }
    } else {
      normalized.limit = 20;
    }

    if (query.sortBy !== undefined) {
      if (typeof query.sortBy !== 'string' || !sortSet.has(query.sortBy)) {
        errors.push({
          field: 'sortBy',
          message: 'Kolom pengurutan (sortBy) tidak termasuk dalam daftar yang diizinkan.',
        });
      }
    }

    if (query.sortOrder !== undefined) {
      if (query.sortOrder !== 'asc' && query.sortOrder !== 'desc') {
        errors.push({ field: 'sortOrder', message: 'sortOrder harus asc atau desc.' });
      }
    }

    if (query.status !== undefined && statusSet.size > 0 && !statusSet.has(query.status)) {
      errors.push({ field: 'status', message: 'Filter status tidak valid.' });
    }

    if (allowServiceCode && query.serviceCode !== undefined && !serviceSet.has(query.serviceCode)) {
      errors.push({
        field: 'serviceCode',
        message: 'serviceCode harus salah satu dari OJEK, MOBIL, FOOD, DELIVERY.',
      });
    }

    if (requireDateRange && (query.from === undefined || query.to === undefined)) {
      errors.push({ field: 'from', message: 'Rentang tanggal from dan to wajib diisi.' });
    }

    if (query.from !== undefined && (typeof query.from !== 'string' || !ISO_UTC_REGEX.test(query.from))) {
      errors.push({ field: 'from', message: 'Format from harus ISO-8601 UTC.' });
    }
    if (query.to !== undefined && (typeof query.to !== 'string' || !ISO_UTC_REGEX.test(query.to))) {
      errors.push({ field: 'to', message: 'Format to harus ISO-8601 UTC.' });
    }
    if (
      typeof query.from === 'string' &&
      typeof query.to === 'string' &&
      ISO_UTC_REGEX.test(query.from) &&
      ISO_UTC_REGEX.test(query.to) &&
      Date.parse(query.from) >= Date.parse(query.to)
    ) {
      errors.push({ field: 'to', message: 'Tanggal to harus lebih besar daripada from.' });
    }

    return errors.length > 0 ? { valid: false, errors } : { valid: true, value: normalized };
  };
}

export function validateCoordinatesPoint(point, fieldPrefix) {
  const errors = [];
  if (!isPlainObject(point)) {
    return [{ field: fieldPrefix, message: `${fieldPrefix} wajib berupa objek lokasi.` }];
  }
  if (typeof point.address !== 'string' || point.address.trim().length < 3 || point.address.trim().length > 500) {
    errors.push({ field: `${fieldPrefix}.address`, message: 'Alamat harus antara 3 hingga 500 karakter.' });
  }
  if (typeof point.lat !== 'number' || !Number.isFinite(point.lat) || point.lat < -90 || point.lat > 90) {
    errors.push({ field: `${fieldPrefix}.lat`, message: 'Latitude harus berada pada rentang -90..90.' });
  }
  if (typeof point.lng !== 'number' || !Number.isFinite(point.lng) || point.lng < -180 || point.lng > 180) {
    errors.push({ field: `${fieldPrefix}.lng`, message: 'Longitude harus berada pada rentang -180..180.' });
  }
  return errors;
}

export function areSameCoordinates(a, b) {
  if (!isPlainObject(a) || !isPlainObject(b)) return false;
  return (
    typeof a.lat === 'number' &&
    typeof b.lat === 'number' &&
    typeof a.lng === 'number' &&
    typeof b.lng === 'number' &&
    Math.abs(a.lat - b.lat) < 1e-6 &&
    Math.abs(a.lng - b.lng) < 1e-6
  );
}

export function isValidPhone(value) {
  return typeof value === 'string' && E164_PHONE_REGEX.test(value.trim());
}

export function isValidEmail(value) {
  return typeof value === 'string' && EMAIL_REGEX.test(value.trim());
}

export function isValidIsoUtc(value) {
  return typeof value === 'string' && ISO_UTC_REGEX.test(value) && !Number.isNaN(Date.parse(value));
}

export function validateNoForbiddenClientFields(body, forbiddenFields) {
  if (!isPlainObject(body)) return [];
  const errors = [];
  for (const field of forbiddenFields) {
    if (Object.hasOwn(body, field)) {
      errors.push({
        field,
        message: `Field ${field} tidak boleh ditetapkan atau diubah oleh klien.`,
      });
    }
  }
  return errors;
}

export function validateCashOnlyPaymentMethod(paymentMethod) {
  if (paymentMethod !== PAYMENT_METHODS.CASH) {
    return [
      {
        field: 'paymentMethod',
        message: 'MVP hanya mendukung metode pembayaran CASH (TD-34).',
      },
    ];
  }
  return [];
}

export function validateDocumentPayload(body) {
  const errors = [];
  if (!isPlainObject(body)) {
    return { valid: false, errors: [{ field: 'body', message: 'Payload dokumen tidak valid.' }] };
  }
  if (!DOCUMENT_TYPES.includes(body.documentType)) {
    errors.push({ field: 'documentType', message: 'documentType harus KTP, SIM, atau STNK.' });
  }
  if (!ALLOWED_DOCUMENT_MIME_TYPES.includes(body.mimeType)) {
    errors.push({
      field: 'mimeType',
      message: 'Format dokumen wajib diisi dan harus image/jpeg, image/png, atau application/pdf.',
    });
  }
  if (
    typeof body.fileSizeBytes !== 'number' ||
    !Number.isInteger(body.fileSizeBytes) ||
    body.fileSizeBytes <= 0 ||
    body.fileSizeBytes > MAX_DOCUMENT_FILE_SIZE_BYTES
  ) {
    errors.push({
      field: 'fileSizeBytes',
      message: `Ukuran file dokumen wajib berupa integer > 0 dan <= ${MAX_DOCUMENT_FILE_SIZE_BYTES} bytes.`,
    });
  }
  if (typeof body.fileBase64 !== 'string' || body.fileBase64.length === 0) {
    errors.push({ field: 'fileBase64', message: 'Konten berkas dokumen wajib diunggah.' });
  } else if (body.fileBase64.length > 7_000_000) {
    errors.push({ field: 'fileBase64', message: 'Ukuran berkas dokumen melebihi batas.' });
  }
  // Reject client-supplied public file URLs (TD-27 enforces server-managed private storage keys).
  if (Object.hasOwn(body, 'fileUrl') || Object.hasOwn(body, 'publicUrl')) {
    errors.push({
      field: 'fileUrl',
      message: 'Klien tidak boleh menentukan URL publik dokumen (TD-27).',
    });
  }
  return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
}
