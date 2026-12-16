export const ENV = Object.freeze({
  appEnv: import.meta.env.VITE_APP_ENV || 'demo',
  clientType: import.meta.env.VITE_CLIENT_TYPE || 'MANAGER_WEB',
});
