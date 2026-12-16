const MAX_LOGGED_PATH_LENGTH = 256;

export function safeLogPath(baseUrl, path) {
  const combined = `${baseUrl || ''}${path || ''}` || '/';
  const withoutQuery = combined.split('?')[0].split('#')[0];
  if (withoutQuery.length <= MAX_LOGGED_PATH_LENGTH) {
    return withoutQuery;
  }
  return `${withoutQuery.slice(0, MAX_LOGGED_PATH_LENGTH)}...`;
}

export function createRequestLogger({ enabled = true, log = console.info } = {}) {
  return function requestLogger(req, res, next) {
    if (!enabled) {
      next();
      return;
    }

    const startedAt = process.hrtime.bigint();
    res.on('finish', () => {
      const elapsedMs = Number(process.hrtime.bigint() - startedAt) / 1e6;
      log(
        JSON.stringify({
          level: 'info',
          event: 'http_request',
          requestId: req.requestId ?? null,
          method: req.method,
          path: safeLogPath(req.baseUrl, req.path),
          statusCode: res.statusCode,
          actorRole: req.auth?.role ?? null,
          durationMs: Number(elapsedMs.toFixed(2)),
          timestamp: new Date().toISOString(),
        })
      );
    });

    next();
  };
}
