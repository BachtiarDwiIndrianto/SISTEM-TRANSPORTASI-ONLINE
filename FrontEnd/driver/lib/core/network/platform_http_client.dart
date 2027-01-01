import 'package:http/http.dart' as http;

import 'platform_http_client_stub.dart'
    if (dart.library.js_interop) 'platform_http_client_web.dart';

/// Selects a browser-safe HTTP client.
///
/// On Flutter web, `http.Client()` resolves to the `dart:io` implementation,
/// which reads `Platform.version` and throws `UnsupportedError` in a browser.
http.Client createPlatformHttpClient() => createHttpClient();
