export function createDbHandler(db) {
  return function handleDb(handler) {
    return async (req, res, next) => {
      try {
        const result = await handler({ db, req });
        res.status(result?.status ?? 200).json({
          data: result?.data ?? null,
          meta: {
            requestId: req.requestId,
            ...(result?.meta ?? {}),
          },
        });
      } catch (error) {
        next(error);
      }
    };
  };
}
