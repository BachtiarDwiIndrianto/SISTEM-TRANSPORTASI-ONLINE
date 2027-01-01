import 'dotenv/config';
import { createApp } from './app.js';
import { loadEnv } from './config/env.js';
import { startWarehouseRefreshScheduler } from './services/warehouseScheduler.js';
import { startOrderLifecycleScheduler } from './services/orderLifecycleService.js';

const config = loadEnv();
const app = createApp(config);
const warehouseScheduler = startWarehouseRefreshScheduler({ db: app.locals.db });
const orderLifecycleScheduler = startOrderLifecycleScheduler({ db: app.locals.db });

const server = app.listen(config.port, () => {
  console.info(
    JSON.stringify({
      level: 'info',
      event: 'server_started',
      port: config.port,
      apiPrefix: config.apiPrefix,
      nodeEnv: config.nodeEnv,
      timestamp: new Date().toISOString(),
    })
  );
});

function shutdown(signal) {
  warehouseScheduler.stop();
  orderLifecycleScheduler.stop();
  console.info(
    JSON.stringify({
      level: 'info',
      event: 'server_shutting_down',
      signal,
      timestamp: new Date().toISOString(),
    })
  );
  server.close(async () => {
    await app.locals.db.close();
    process.exit(0);
  });
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
