import 'dart:async';
import 'package:dio/dio.dart';
import 'auth_storage.dart';

class Api {
  // نسخة واحدة لكل التطبيق حتى يعيد استخدام الاتصال
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  Future _buildHeaders([Map<String, dynamic>? extraHeaders]) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final token = await AuthStorage.getToken();
    if (token != null && token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${token.trim()}';
    }

    if (extraHeaders != null) {
      extraHeaders.forEach((key, value) {
        if (value != null) {
          headers[key.toString()] = value.toString();
        }
      });
    }

    return headers;
  }

  String _extractErrorMessage(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        if (data['message'] != null && data['message'].toString().isNotEmpty) {
          return data['message'].toString();
        }
        if (data['error'] != null && data['error'].toString().isNotEmpty) {
          return data['error'].toString();
        }
      }
      if (error.response?.statusCode == 401) {
        return 'Unauthenticated';
      }
      return error.message ?? 'Network error';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<dynamic> get({
    required String url,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get(
        url,
        options: Options(headers: await _buildHeaders(headers)),
      );
      return response.data;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<dynamic> post({
    required String url,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: body,
        options: Options(headers: await _buildHeaders(headers)),
      );
      return response.data;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<dynamic> put({
    required String url,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.put(
        url,
        data: body,
        options: Options(headers: await _buildHeaders(headers)),
      );
      return response.data;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<dynamic> patch({
    required String url,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.patch(
        url,
        data: body,
        options: Options(headers: await _buildHeaders(headers)),
      );
      return response.data;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<dynamic> delete({
    required String url,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.delete(
        url,
        data: body,
        options: Options(headers: await _buildHeaders(headers)),
      );
      return response.data;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }
}
