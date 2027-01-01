import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

FirebaseOptions? configuredFirebaseOptions() {
  if (kIsWeb) return null;
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  const androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  const androidApiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  const iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  const iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  const iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');
  if (projectId.isEmpty || senderId.isEmpty) return null;

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      if (androidAppId.isEmpty || androidApiKey.isEmpty) return null;
      return FirebaseOptions(
        apiKey: androidApiKey,
        appId: androidAppId,
        messagingSenderId: senderId,
        projectId: projectId,
      );
    case TargetPlatform.iOS:
      if (iosAppId.isEmpty || iosApiKey.isEmpty || iosBundleId.isEmpty) {
        return null;
      }
      return FirebaseOptions(
        apiKey: iosApiKey,
        appId: iosAppId,
        messagingSenderId: senderId,
        projectId: projectId,
        iosBundleId: iosBundleId,
      );
    default:
      return null;
  }
}
