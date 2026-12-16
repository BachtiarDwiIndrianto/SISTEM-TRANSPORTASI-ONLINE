import { createApp } from './app.js';
import { loadEnv } from './config/env.js';

const config = loadEnv();
const app = createApp(config);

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
  console.info(
    JSON.stringify({
      level: 'info',
      event: 'server_shutting_down',
      signal,
      timestamp: new Date().toISOString(),
    })
  );
  server.close(() => process.exit(0));
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
