import { Router } from 'express';
import { CLIENT_TYPES, ROLES } from '../../config/constants.js';
import { requireClientType, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { isPlainObject, validateNoForbiddenClientFields } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import {
  createSavedAddress,
  getCustomerProfile,
  getCustomerWallet,
  listOrderMessages,
  listSavedAddresses,
  sendOrderMessage,
  updateCustomerProfile,
} from '../../services/customerDriverService.js';
import { getOrderRating, submitOrderRating } from '../../services/ratingService.js';

export function createCustomersRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);
  const guardCustomer = [
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP),
    requireRole(ROLES.CUSTOMER),
  ];

  router.get(
    '/customers/me',
    ...guardCustomer,
    live
      ? handle(getCustomerProfile)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'profil pelanggan' })
  );

  router.get(
    '/customers/me/wallet',
    ...guardCustomer,
    live
      ? handle(getCustomerWallet)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'ringkasan dompet pelanggan' })
  );

  router.patch(
    '/customers/me',
    ...guardCustomer,
    validateRequest({
      body: (body) => {
        if (!isPlainObject(body)) {
          return { valid: false, errors: [{ field: 'body', message: 'Payload profil tidak valid.' }] };
        }
        const errors = validateNoForbiddenClientFields(body, [
          'role',
          'status_akun',
          'accountStatus',
          'password',
          'password_hash',
        ]);
        if (body.name !== undefined && (typeof body.name !== 'string' || body.name.trim().length < 2)) {
          errors.push({ field: 'name', message: 'Nama minimal 2 karakter.' });
        }
        if (body.gender !== undefined && body.gender !== 'L' && body.gender !== 'P') {
          errors.push({ field: 'gender', message: 'gender harus L atau P.' });
        }
        return errors.length > 0 ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(updateCustomerProfile)
      : createTbdFeatureHandler({ gateId: 'TD-22', featureName: 'pembaruan profil pelanggan' })
  );

  router.get(
    '/customers/me/addresses',
    ...guardCustomer,
    live ? handle(listSavedAddresses) : createTbdFeatureHandler({ gateId: 'TD-16, TD-26', featureName: 'alamat tersimpan' })
  );

  router.post(
    '/customers/me/addresses',
    ...guardCustomer,
    validateRequest({
      body: (body) => {
        const errors = [];
        if (typeof body?.label !== 'string' || !body.label.trim()) errors.push({ field: 'label', message: 'label wajib diisi.' });
        if (typeof body?.addressLine !== 'string' || !body.addressLine.trim()) errors.push({ field: 'addressLine', message: 'addressLine wajib diisi.' });
        if (body?.latitude !== undefined && (typeof body.latitude !== 'number' || body.latitude < -90 || body.latitude > 90)) errors.push({ field: 'latitude', message: 'latitude tidak valid.' });
        if (body?.longitude !== undefined && (typeof body.longitude !== 'number' || body.longitude < -180 || body.longitude > 180)) errors.push({ field: 'longitude', message: 'longitude tidak valid.' });
        return errors.length ? { valid: false, errors } : { valid: true, value: body };
      },
    }),
    live
      ? handle(createSavedAddress)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-26', featureName: 'penyimpanan alamat' })
  );

  router.get(
    '/orders/:orderId/messages',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({ params: (params) => (/^[1-9]\d*$/.test(params?.orderId ?? '') ? { valid: true, value: params } : { valid: false, errors: [{ field: 'orderId', message: 'orderId tidak valid.' }] }) }),
    live ? handle(listOrderMessages) : createTbdFeatureHandler({ gateId: 'TD-16, TD-18', featureName: 'pesanan teks' })
  );

  router.get(
    '/orders/:orderId/ratings',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP, CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      params: (params) => (/^[1-9]\d*$/.test(params?.orderId ?? '')
        ? { valid: true, value: params }
        : { valid: false, errors: [{ field: 'orderId', message: 'orderId harus berupa bilangan bulat positif.' }] }),
    }),
    live ? handle(getOrderRating) : createTbdFeatureHandler({ gateId: 'TD-21', featureName: 'rating pesanan' })
  );

  router.post(
    '/orders/:orderId/ratings',
    authenticate,
    requireClientType(CLIENT_TYPES.CUSTOMER_APP, CLIENT_TYPES.DRIVER_APP),
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      params: (params) => (/^[1-9]\d*$/.test(params?.orderId ?? '')
        ? { valid: true, value: params }
        : { valid: false, errors: [{ field: 'orderId', message: 'orderId harus berupa bilangan bulat positif.' }] }),
      body: (body) => (Number.isInteger(body?.rating) && body.rating >= 1 && body.rating <= 5
        ? { valid: true, value: body }
        : { valid: false, errors: [{ field: 'rating', message: 'Rating harus berupa bilangan bulat dari 1 sampai 5.' }] }),
    }),
    live ? handle(submitOrderRating) : createTbdFeatureHandler({ gateId: 'TD-21', featureName: 'rating pesanan' })
  );

  router.post(
    '/orders/:orderId/messages',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER),
    validateRequest({
      params: (params) => (/^[1-9]\d*$/.test(params?.orderId ?? '') ? { valid: true, value: params } : { valid: false, errors: [{ field: 'orderId', message: 'orderId tidak valid.' }] }),
      body: (body) => (typeof body?.body === 'string' && body.body.trim().length > 0 && body.body.length <= 1000 ? { valid: true, value: body } : { valid: false, errors: [{ field: 'body', message: 'Pesan wajib diisi dan maksimal 1000 karakter.' }] }),
    }),
    live ? handle(sendOrderMessage) : createTbdFeatureHandler({ gateId: 'TD-16, TD-18', featureName: 'pengiriman pesan teks' })
  );

  return router;
}
