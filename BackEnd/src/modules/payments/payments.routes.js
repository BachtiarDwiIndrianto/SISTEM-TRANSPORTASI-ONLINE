import { Router } from 'express';
import { ROLES } from '../../config/constants.js';
import { requirePermission, requireRole } from '../../middlewares/authorize.js';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { validateRequest } from '../../middlewares/validate.js';
import { validatePositiveIntParam } from '../../utils/validators.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { getPayment } from '../../services/orderService.js';

export function createPaymentsRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.get(
    '/orders/:id/payment',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    (req, res, next) => {
      if (req.auth.role === ROLES.ADMIN) {
        requirePermission('admin.payments.read')(req, res, next);
        return;
      }
      next();
    },
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    live
      ? handle(getPayment)
      : createTbdFeatureHandler({ gateId: 'TD-16, TD-17', featureName: 'status dan rincian pembayaran' })
  );

  // EP-PAY-002: Strictly blocked until TD-14 (PRD_S:D-18) is approved.
  router.post(
    '/orders/:id/payment/cash-confirm',
    authenticate,
    requireRole(ROLES.CUSTOMER, ROLES.DRIVER, ROLES.ADMIN),
    validateRequest({
      params: validatePositiveIntParam('id'),
    }),
    createTbdFeatureHandler({
      gateId: 'TD-14',
      featureName: 'konfirmasi pembayaran tunai',
      statusCode: 501,
      code: 'CASH_CONFIRMATION_NOT_ENABLED',
      message:
        'Mekanisme konfirmasi pembayaran tunai belum diaktifkan sebelum keputusan operasional TD-14 disahkan.',
    })
  );

  return router;
}
