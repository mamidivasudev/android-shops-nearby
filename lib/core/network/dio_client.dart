import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class DioClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _AuthInterceptor(dio),
      if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true),
    ]);

    return dio;
  }
}

class _AuthInterceptor extends Interceptor {
  final Dio dio;
  _AuthInterceptor(this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Attempt token refresh
      try {
        final prefs = await SharedPreferences.getInstance();
        final refreshToken = prefs.getString(AppConstants.refreshTokenKey);
        if (refreshToken == null) throw const UnauthorizedException();

        final response = await dio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
          options: Options(headers: {'Authorization': null}),
        );

        final newToken = response.data['accessToken'] as String;
        await prefs.setString(AppConstants.tokenKey, newToken);

        // Retry original request
        final cloned = err.requestOptions;
        cloned.headers['Authorization'] = 'Bearer $newToken';
        final retried = await dio.fetch(cloned);
        return handler.resolve(retried);
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(AppConstants.tokenKey);
        await prefs.remove(AppConstants.refreshTokenKey);
      }
    }
    handler.next(err);
  }
}

/// Maps [DioException] to typed [AppException].
AppException handleDioException(DioException e) {
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.unknown) {
    return const NetworkException();
  }
  final statusCode = e.response?.statusCode;
  final msg = e.response?.data?['message'] as String? ??
      e.response?.data?['error'] as String? ??
      'Server error';

  switch (statusCode) {
    case 401:
      return UnauthorizedException(msg);
    case 403:
      return ForbiddenException(msg);
    case 404:
      return NotFoundException(msg);
    default:
      return ServerException(msg, statusCode: statusCode);
  }
}
