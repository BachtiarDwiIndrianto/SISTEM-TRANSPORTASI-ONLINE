import { AppError } from './errorHandler.js';

/**
 * Validates req.body, req.query, and req.params using lightweight validator functions
 * returning `{ valid, value, errors }` until the schema library decision (TD-26) is finalized.
 */
export function validateRequest(validators = {}) {
  return function validateMiddleware(req, _res, next) {
    const details = [];

    for (const target of ['params', 'query', 'body']) {
      const validator = validators[target];
      if (!validator) continue;

      const result = validator(req[target]);
      if (!result || !result.valid) {
        const errors = Array.isArray(result?.errors) ? result.errors : [];
        for (const item of errors) {
          details.push({ location: target, ...item });
        }
        if (errors.length === 0) {
          details.push({
            location: target,
            field: target,
            message: `Data ${target} tidak valid.`,
          });
        }
      } else if (result.value !== undefined) {
        req.validated = req.validated ?? {};
        req.validated[target] = result.value;
        // Express 5 defines req.query as a read-only getter; avoid reassigning it.
        if (target !== 'query') {
          req[target] = result.value;
        }
      }
    }

    if (details.length > 0) {
      next(
        new AppError(
          422,
          'VALIDATION_ERROR',
          'Permintaan tidak memenuhi validasi input.',
          details
        )
      );
      return;
    }

    next();
  };
}
