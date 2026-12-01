import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/config/app_config.dart';
import '../storage/secure_storage_service.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final status = error.response?.statusCode;
        final isAuthEndpoint = error.requestOptions.path.contains('/auth/');
        final alreadyRetried = error.requestOptions.extra['_retried'] == true;

        if (status == 401 && !isAuthEndpoint && !alreadyRetried) {
          final refreshToken = await storage.getRefreshToken();
          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
              final response = await refreshDio.post<Map<String, dynamic>>(
                '/auth/refresh',
                data: {'refreshToken': refreshToken},
              );
              final data = response.data?['data'] as Map<String, dynamic>?;
              if (data != null) {
                final nextAccess = data['accessToken'] as String;
                final nextRefresh = data['refreshToken'] as String;
                await storage.saveTokens(
                  accessToken: nextAccess,
                  refreshToken: nextRefresh,
                );
                error.requestOptions.extra['_retried'] = true;
                error.requestOptions.headers['Authorization'] = 'Bearer $nextAccess';
                final cloned = await dio.fetch(error.requestOptions);
                handler.resolve(cloned);
                return;
              }
            } catch (_) {
              await storage.clearTokens();
            }
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});

ApiException mapDioError(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Unable to reach SecondStitch servers. Please check your connection.',
        code: 'NETWORK_ERROR',
      );
    }
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        return ApiException(
          message: (errObj['message'] as String?) ?? 'Request failed',
          statusCode: error.response?.statusCode,
          code: errObj['code'] as String?,
        );
      }
      if (data['message'] is String) {
        return ApiException(
          message: data['message'] as String,
          statusCode: error.response?.statusCode,
        );
      }
    }
    return ApiException(
      message: error.message ?? 'Something went wrong',
      statusCode: error.response?.statusCode,
    );
  }
  return ApiException(message: error.toString());
}
