import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (kIsWeb) return 'http://127.0.0.1:5000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  static String get apiBaseUrl => '$baseUrl/api';

  /// Maps seeded `/uploads/catalog/<name>` paths to bundled local fashion photography
  /// so editorial imagery renders crisply offline or on any device, while user-uploaded
  /// photos resolve via the live API base URL.
  static String? localCatalogAssetFor(String path) {
    if (!path.startsWith('/uploads/catalog/')) return null;
    final fileName = path.split('/').last;
    return 'assets/images/$fileName';
  }

  static String resolveRemoteImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return '$baseUrl/$path';
  }
}
