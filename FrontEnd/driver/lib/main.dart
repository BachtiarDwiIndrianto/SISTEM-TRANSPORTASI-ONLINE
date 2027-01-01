import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/api_service.dart';
import 'core/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PushNotificationService.instance.initialize();

  // Inisialisasi ApiService singleton — terhubung ke backend Express + Supabase.
  ApiService.instance;

  FlutterError.onError = (FlutterErrorDetails details) {
    final message = details.exceptionAsString();
    if (message.contains('ViewInsets cannot be negative') ||
        message.contains('_viewInsets.isNonNegative')) {
      return;
    }
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    final message = error.toString();
    if (message.contains('ViewInsets cannot be negative') ||
        message.contains('_viewInsets.isNonNegative')) {
      return true;
    }
    if (kDebugMode) {
      debugPrint('Uncaught error: $message');
      debugPrintStack(stackTrace: stack);
    }
    return true;
  };

  runApp(const DriverApp());
}
