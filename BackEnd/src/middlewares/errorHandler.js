export class AppError extends Error {
  constructor(statusCode, code, message, details = []) {
    super(message);
    this.name = 'AppError';
    this.statusCode = statusCode;
    this.code = code;
    this.details = details;
  }
}

function sendErrorEnvelope(req, res, statusCode, code, message, details = []) {
  res.status(statusCode).json({
    error: {
      code,
      message,
      details,
    },
    requestId: req.requestId,
  });
}

export function notFoundHandler(req, res) {
  sendErrorEnvelope(req, res, 404, 'NOT_FOUND', 'Endpoint tidak ditemukan.');
}

export function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    next(err);
    return;
  }

  // Express body parser throws SyntaxError with status 400 and type 'entity.parse.failed'.
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    sendErrorEnvelope(req, res, 400, 'INVALID_JSON', 'Format JSON pada permintaan tidak valid.');
    return;
  }

  if (err?.type === 'entity.too.large' || err?.status === 413) {
    sendErrorEnvelope(
      req,
      res,
      413,
      'PAYLOAD_TOO_LARGE',
      'Ukuran permintaan melebihi batas yang diizinkan.'
    );
    return;
  }

  if (err?.status === 415) {
    sendErrorEnvelope(
      req,
      res,
      415,
      'UNSUPPORTED_MEDIA_TYPE',
      'Tipe media permintaan tidak didukung.'
    );
    return;
  }

  if (err instanceof AppError) {
    sendErrorEnvelope(req, res, err.statusCode, err.code, err.message, err.details);
    return;
  }

  // Log only the error name. Messages and stacks can contain credentials or payload data.
  console.error(
    JSON.stringify({
      level: 'error',
      event: 'unhandled_error',
      requestId: req.requestId,
      errorName: err?.name || 'Error',
      timestamp: new Date().toISOString(),
    })
  );

  sendErrorEnvelope(req, res, 500, 'INTERNAL_SERVER_ERROR', 'Terjadi kesalahan pada server.');
}
