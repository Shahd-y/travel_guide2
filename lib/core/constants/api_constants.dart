import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String apiBaseUrlEnvironmentKey = 'API_BASE_URL';
  static const String webLocalBaseUrl = 'http://localhost:8000/api';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api';
  // Backend LAN address used by the development server (physical Android devices).
  // Override with --dart-define=API_BASE_URL=... when the network address changes.
  static const String realDeviceBaseUrl = 'http://10.250.227.61:8000/api';

  static const String baseUrl = String.fromEnvironment(
    apiBaseUrlEnvironmentKey,
    defaultValue: kIsWeb ? webLocalBaseUrl : realDeviceBaseUrl,
  );

  static const String tours = '/tours';
  static const String trips = '/trips';
}
