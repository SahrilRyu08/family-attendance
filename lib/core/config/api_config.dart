
import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static const String apiPrefix = '/api/v1';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000$apiPrefix';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:3000$apiPrefix';

      case TargetPlatform.iOS:
        return 'http://127.0.0.1:3000$apiPrefix';

      default:
        return 'http://localhost:3000$apiPrefix';
    }
  }
}
