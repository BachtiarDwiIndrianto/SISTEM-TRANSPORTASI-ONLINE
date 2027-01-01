import { areSameCoordinates, isPlainObject, validateCoordinatesPoint, validateNoForbiddenClientFields } from '../../utils/validators.js';

const forbiddenPriceFields = ['estimatedFare', 'finalFare', 'fare', 'price', 'tarif', 'total'];

export function validateCheckoutEstimate(body) {
  if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload estimasi tidak valid.' }] };
  if (body.serviceCode !== 'FOOD' && body.serviceCode !== 'DELIVERY') {
    return { valid: false, errors: [{ field: 'serviceCode', message: 'serviceCode harus FOOD atau DELIVERY.' }] };
  }
  const errors = [...validateNoForbiddenClientFields(body, forbiddenPriceFields)];
  if (body.promoCode !== undefined && (typeof body.promoCode !== 'string' || !/^[A-Za-z0-9_-]{3,40}$/.test(body.promoCode.trim()))) errors.push({ field: 'promoCode', message: 'Kode Promo tidak valid.' });
  if (body.serviceCode === 'FOOD') {
    if (typeof body.merchantId !== 'string' || !/^[1-9]\d*$/.test(body.merchantId)) errors.push({ field: 'merchantId', message: 'merchantId harus integer positif.' });
    if (!Array.isArray(body.items) || body.items.length < 1 || body.items.length > 30) errors.push({ field: 'items', message: 'Pilih 1 sampai 30 item menu.' });
    else {
      const ids = new Set();
      body.items.forEach((item, index) => {
        if (!isPlainObject(item) || typeof item.menuItemId !== 'string' || !/^[1-9]\d*$/.test(item.menuItemId)) errors.push({ field: `items.${index}.menuItemId`, message: 'ID menu tidak valid.' });
        else if (ids.has(item.menuItemId)) errors.push({ field: `items.${index}.menuItemId`, message: 'Item menu tidak boleh duplikat.' });
        else ids.add(item.menuItemId);
        if (!Number.isInteger(item?.quantity) || item.quantity < 1 || item.quantity > 99) errors.push({ field: `items.${index}.quantity`, message: 'Jumlah item harus 1 sampai 99.' });
      });
    }
    errors.push(...validateCoordinatesPoint(body.dropoff, 'dropoff'));
  } else {
    errors.push(...validateCoordinatesPoint(body.pickup, 'pickup'), ...validateCoordinatesPoint(body.dropoff, 'dropoff'));
    if (areSameCoordinates(body.pickup, body.dropoff)) errors.push({ field: 'dropoff', message: 'Titik jemput dan tujuan tidak boleh sama.' });
    if (typeof body.recipientName !== 'string' || body.recipientName.trim().length < 2 || body.recipientName.length > 120) errors.push({ field: 'recipientName', message: 'Nama penerima wajib 2 sampai 120 karakter.' });
    if (typeof body.recipientPhone !== 'string' || !/^\+?[1-9]\d{7,14}$/.test(body.recipientPhone.trim())) errors.push({ field: 'recipientPhone', message: 'Nomor penerima harus 8 sampai 15 digit dengan kode negara.' });
    if (typeof body.itemDescription !== 'string' || body.itemDescription.trim().length < 5 || body.itemDescription.length > 500) errors.push({ field: 'itemDescription', message: 'Deskripsi barang wajib 5 sampai 500 karakter.' });
    for (const field of ['weightKg', 'lengthCm', 'widthCm', 'heightCm']) if (typeof body[field] !== 'number' || !Number.isFinite(body[field]) || body[field] <= 0) errors.push({ field, message: `${field} harus berupa angka positif.` });
  }
  if (body.note !== undefined && (typeof body.note !== 'string' || body.note.length > 500)) errors.push({ field: 'note', message: 'Catatan maksimal 500 karakter.' });
  return errors.length ? { valid: false, errors } : { valid: true, value: body };
}

export function validateCheckoutOrder(body) {
  if (!isPlainObject(body)) return { valid: false, errors: [{ field: 'body', message: 'Payload checkout tidak valid.' }] };
  const errors = [...validateNoForbiddenClientFields(body, forbiddenPriceFields)];
  if (typeof body.estimateRef !== 'string' || body.estimateRef.length < 20 || body.estimateRef.length > 16_384) errors.push({ field: 'estimateRef', message: 'estimateRef tidak valid.' });
  return errors.length ? { valid: false, errors } : { valid: true, value: body };
}
