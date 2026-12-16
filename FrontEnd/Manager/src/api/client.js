export const MANAGER_API_STATUS = 'DISABLED_IN_DEMO';

export async function apiRequest() {
  throw new Error('Permintaan backend tidak tersedia dalam mode DEMO Manager.');
}
