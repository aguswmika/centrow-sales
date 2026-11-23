import 'package:package_info_plus/package_info_plus.dart';

abstract final class AppConfig {
  static const String appName = 'Centrow Sales';

  /// Single source of truth is `version:` in pubspec.yaml. Populated by
  /// [init] at startup; the fallback only applies before init (e.g. in tests).
  static String appVersion = '0.0.0';
  static String buildNumber = '0';

  static Future<void> init() async {
    final info = await PackageInfo.fromPlatform();
    appVersion = info.version;
    buildNumber = info.buildNumber;
  }

  static const bool isProd = false;
  static const String apiBaseUrl = isProd
      ? 'https://erp.nohama.id/api'
      : 'http://10.0.2.2:8000/api';
  // : 'http://127.0.0.1:8000/api';
  // : 'http://192.168.68.161:8001/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
