import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/api_constants.dart';
import '../error/exceptions.dart' as app_exceptions;

class ApiClient {
  final Dio _dio;
  final SupabaseClient _supabase;

  ApiClient({Dio? dio, SupabaseClient? supabaseClient})
      : _dio = dio ?? Dio(),
        _supabase = supabaseClient ?? Supabase.instance.client {
    _dio.options.baseUrl = ApiConstants.baseUrl;
    _dio.options.connectTimeout = const Duration(milliseconds: 30000);
    _dio.options.receiveTimeout = const Duration(milliseconds: 30000);
    _dio.options.headers.addAll(ApiConstants.defaultHeaders);

    // Add interceptors
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      logPrint: (object) => print(object.toString()),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException error, ErrorInterceptorHandler handler) {
        final exception = _handleDioError(error);
        handler.reject(DioException(
          requestOptions: error.requestOptions,
          error: exception,
        ));
      },
    ));
  }

  // Supabase Edge Function calls
  Future<Map<String, dynamic>> callEdgeFunction(
    String functionName,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _supabase.functions.invoke(
        functionName,
        body: body,
      );

      if (response.status != ApiConstants.successStatusCode) {
        throw app_exceptions.ServerException(
          response.data['message'] ?? 'Error del servidor',
          statusCode: response.status,
        );
      }

      return response.data as Map<String, dynamic>;
    } catch (e) {
      if (e is app_exceptions.ServerException) rethrow;
      throw app_exceptions.ServerException('Error al llamar función: $e');
    }
  }

  // HTTP GET
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // HTTP POST
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // HTTP PUT
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // HTTP DELETE
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await _dio.delete(endpoint);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Set authorization token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Remove authorization token
  void removeAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  // Error handler
  Exception _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const app_exceptions.ConnectionException('Timeout de conexión');

      case DioExceptionType.connectionError:
        return const app_exceptions.ConnectionException('Error de conexión');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? 'Error del servidor';

        switch (statusCode) {
          case ApiConstants.badRequestStatusCode:
            return app_exceptions.ValidationException(message);
          case ApiConstants.unauthorizedStatusCode:
            return app_exceptions.AuthException(message, code: 'unauthorized');
          case ApiConstants.forbiddenStatusCode:
            return app_exceptions.AuthException(message, code: 'forbidden');
          case ApiConstants.notFoundStatusCode:
            return app_exceptions.ServerException(message, statusCode: statusCode);
          case ApiConstants.conflictStatusCode:
            return app_exceptions.ValidationException(message);
          default:
            return app_exceptions.ServerException(message, statusCode: statusCode);
        }

      case DioExceptionType.cancel:
        return const app_exceptions.ConnectionException('Petición cancelada');

      case DioExceptionType.unknown:
      default:
        return app_exceptions.ServerException('Error desconocido: ${error.message}');
    }
  }
}