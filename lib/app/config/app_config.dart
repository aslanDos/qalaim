import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig({required String apiBaseUrl}) : apiBaseUri = Uri.parse(apiBaseUrl) {
    if (!['http', 'https'].contains(apiBaseUri.scheme) ||
        apiBaseUri.host.isEmpty ||
        apiBaseUri.userInfo.isNotEmpty ||
        apiBaseUri.hasQuery ||
        apiBaseUri.hasFragment ||
        (apiBaseUri.path.isNotEmpty && apiBaseUri.path != '/')) {
      throw ArgumentError(
        'API_BASE_URL must be an HTTP(S) origin without a path or credentials.',
      );
    }
    if (kReleaseMode && apiBaseUri.scheme != 'https') {
      throw ArgumentError('Release builds require an HTTPS API_BASE_URL.');
    }
  }

  final Uri apiBaseUri;

  factory AppConfig.fromEnvironment() {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return AppConfig(apiBaseUrl: configured);
    if (kReleaseMode) {
      throw StateError('API_BASE_URL is required in release mode.');
    }
    return AppConfig(
      apiBaseUrl: defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:8080'
          : 'http://localhost:8080',
    );
  }
}
