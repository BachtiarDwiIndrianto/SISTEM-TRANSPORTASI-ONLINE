import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PushNotificationService.instance.initialize();

  // Tangkap error engine Flutter (termasuk ViewInsets bug di web)
  // agar tidak crash app — cukup log ke console.
  FlutterError.onError = (FlutterErrorDetails details) {
    final message = details.exceptionAsString();

    // Abaikan known Flutter web engine bug: ViewInsets negative assertion
    // https://github.com/flutter/flutter/issues/179208
    if (message.contains('ViewInsets cannot be negative') ||
        message.contains('_viewInsets.isNonNegative')) {
      return;
    }

    // Error lain tetap dilaporkan normal
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  // Tangkap error async yang tidak tertangkap (termasuk dari engine web)
  PlatformDispatcher.instance.onError = (error, stack) {
    final message = error.toString();
    if (message.contains('ViewInsets cannot be negative') ||
        message.contains('_viewInsets.isNonNegative')) {
      return true; // ditangani, jangan propagate
    }
    if (kDebugMode) {
      debugPrint('Uncaught error: $message');
      debugPrintStack(stackTrace: stack);
    }
    return true;
  };

  runApp(const PelangganApp());
}
