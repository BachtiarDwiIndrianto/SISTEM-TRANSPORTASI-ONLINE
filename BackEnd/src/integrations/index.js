import { createMapProviderStub } from './maps/mapProvider.js';
import { createOtpProviderStub } from './otp/otpProvider.js';
import { createPushProviderStub } from './notifications/pushProvider.js';
import { createPrivateDocumentStorageStub } from './storage/privateDocumentStorage.js';

export function createIntegrationRegistry(config) {
  const integrationConfig = config?.integrations ?? {};

  const maps = createMapProviderStub({
    providerName: integrationConfig.mapProvider,
  });
  const otp = createOtpProviderStub({
    providerName: integrationConfig.otpProvider,
  });
  const notifications = createPushProviderStub({
    providerName: integrationConfig.pushProvider,
  });
  const storage = createPrivateDocumentStorageStub({
    providerName: integrationConfig.storageProvider,
    localStorageDir: integrationConfig.localStorageDir,
  });

  return Object.freeze({
    maps,
    otp,
    notifications,
    storage,
    getStatusSummary() {
      return {
        maps: maps.getDescriptor(),
        otp: otp.getDescriptor(),
        notifications: notifications.getDescriptor(),
        storage: storage.getDescriptor(),
      };
    },
  });
}
