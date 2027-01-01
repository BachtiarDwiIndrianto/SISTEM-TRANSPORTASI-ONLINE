# FCM setup gate

The backend FCM adapter and durable delivery queue are implemented, but push stays disabled until a Firebase project is configured.

## Backend secrets

Set these through the deployment secret manager, never in Git:

- `PUSH_PROVIDER=fcm`
- `FCM_PROJECT_ID=<Firebase project ID>`
- `FCM_SERVICE_ACCOUNT_JSON=<service-account JSON>`
- `PUSH_TOKEN_ENCRYPTION_KEY=<base64url encoding of 32 random bytes>`

Grant the service account Firebase Cloud Messaging send permission and enable the FCM HTTP v1 API. The server obtains short-lived OAuth access tokens from the service-account key; it does not store OAuth tokens.

Apply `src/db/push-notification-migration.sql` before enabling FCM. The trigger queues pushes for notifications, and the worker retries transient failures up to eight attempts. Invalid registration tokens are removed. Device tokens are encrypted at rest; the keyed hash remains for uniqueness.

## Flutter apps

Register the Pelanggan and Driver Android/iOS apps in one Firebase project. Copy each app's `dart_defines.example.json` to the ignored local file `dart_defines.json` and fill the Firebase project ID, sender ID, platform app IDs, and public API keys from Firebase Console. Run each app with `--dart-define-from-file=dart_defines.json`.

The Flutter clients initialize Firebase only when that platform's options are present, request notification permission after sign-in, register the device token with a stable installation ID stored in secure storage, and update the backend when FCM rotates the token. They unregister the device on logout. Android 13+ permission is declared in both manifests. Foreground messages are shown as OS notifications; FCM notification payloads are displayed by the operating system while apps are in the background or terminated. The in-app inbox remains available for notification history.

Firebase client identifiers are public configuration, not server credentials. iOS requires APNs credentials in Firebase Console and a signed app with Push Notifications capability. APNs credentials and Firebase app IDs are project-specific and must be added by the project owner. The repository does not contain a Firebase project configuration, APNs credentials, or FCM service account, so live delivery stays disabled until the project owner configures them.

## Verification gate

Use a Firebase test project and physical Android/iOS devices. Verify foreground, background, terminated-app delivery, token rotation, logout deletion, retry, and invalid-token cleanup before opening push for pilot users.
