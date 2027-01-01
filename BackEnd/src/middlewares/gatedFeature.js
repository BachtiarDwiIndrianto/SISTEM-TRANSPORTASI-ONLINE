import { AppError } from './errorHandler.js';

export function createTbdFeatureHandler({
  gateId,
  featureName,
  statusCode = 501,
  code = 'FEATURE_GATED_TBD',
  message,
}) {
  return function tbdFeatureHandler(_req, _res, next) {
    next(
      new AppError(
        statusCode,
        code,
        message || `Fitur ${featureName} belum aktif dan menunggu persetujuan ${gateId}.`,
        [{ gateId, active: false }]
      )
    );
  };
}

export function createCr001BlockedHandler({ gateIds, featureName }) {
  return function cr001BlockedHandler(_req, _res, next) {
    next(
      new AppError(
        422,
        'RULES_NOT_CONFIGURED',
        `Fitur ${featureName} belum tersedia karena aturan bisnis (${gateIds.join(', ')}) belum ditetapkan.`,
        [{ gateIds, active: false }]
      )
    );
  };
}

export function createUnreleasedFeatureGate({ gateIds, featureName }) {
  return function unreleasedFeatureGate(_req, _res, next) {
    next(
      new AppError(
        501,
        'FEATURE_GATED_TBD',
        `Fitur ${featureName} belum tersedia untuk penggunaan operasional.`,
        [{ gateIds, active: false }]
      )
    );
  };
}
