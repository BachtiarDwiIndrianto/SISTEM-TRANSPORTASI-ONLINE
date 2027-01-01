import 'package:http/browser_client.dart' as browser_http;
import 'package:http/http.dart' as http;

http.Client createHttpClient() => browser_http.BrowserClient();
