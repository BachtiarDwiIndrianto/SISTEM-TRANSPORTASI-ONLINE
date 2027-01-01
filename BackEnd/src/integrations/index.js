import { createMapProviderStub, createOsrmMapProvider } from './maps/mapProvider.js';
import { createOtpProviderStub } from './otp/otpProvider.js';
import { createTwilioOtpProvider } from './otp/twilioOtpProvider.js';
import { createPushProviderStub } from './notifications/pushProvider.js';
import { createFcmPushProvider } from './notifications/fcmPushProvider.js';
import { createPrivateDocumentStorage } from './storage/privateDocumentStorage.js';

export function createIntegrationRegistry(config) {
  const integrationConfig = config?.integrations ?? {};

  const maps = integrationConfig.mapProvider === 'osrm'
    ? createOsrmMapProvider({ config: { integrations: integrationConfig } })
    : createMapProviderStub({ providerName: integrationConfig.mapProvider });
  const otp = integrationConfig.otpProvider === 'twilio'
    ? createTwilioOtpProvider({
        accountSid: integrationConfig.twilioAccountSid,
        authToken: integrationConfig.twilioAuthToken,
        fromNumber: integrationConfig.twilioFromNumber,
        messagingServiceSid: integrationConfig.twilioMessagingServiceSid,
      })
    : createOtpProviderStub({ providerName: integrationConfig.otpProvider });
  const notifications = integrationConfig.pushProvider === 'fcm'
    ? createFcmPushProvider({ projectId: integrationConfig.fcmProjectId, serviceAccountJson: integrationConfig.fcmServiceAccountJson })
    : createPushProviderStub({ providerName: integrationConfig.pushProvider });
  const storage = createPrivateDocumentStorage({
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
