const REFRESH_INTERVAL_MS = 60 * 60 * 1000;
const LOOKBACK_DAYS = 42;

function utcDateDaysAgo(days) {
  const date = new Date();
  date.setUTCDate(date.getUTCDate() - days);
  return date.toISOString().slice(0, 10);
}

export function startWarehouseRefreshScheduler({ db, intervalMs = REFRESH_INTERVAL_MS } = {}) {
  if (!db?.isEnabled?.()) return Object.freeze({ stop() {}, refreshNow: async () => false });
  let stopped = false;
  let running = false;

  async function refreshNow() {
    if (stopped || running) return false;
    running = true;
    const from = utcDateDaysAgo(LOOKBACK_DAYS);
    const to = new Date().toISOString().slice(0, 10);
    try {
      await db.query('CALL analytics.refresh_order_daily($1::date, $2::date)', [from, to]);
      console.info(JSON.stringify({ event: 'warehouse_refresh_complete', from, to }));
      return true;
    } catch (error) {
      console.error(JSON.stringify({ event: 'warehouse_refresh_failed', message: error?.message ?? 'unknown error' }));
      return false;
    } finally {
      running = false;
    }
  }

  void refreshNow();
  const timer = setInterval(() => void refreshNow(), intervalMs);
  timer.unref?.();

  return Object.freeze({
    refreshNow,
    stop() {
      stopped = true;
      clearInterval(timer);
    },
  });
}
