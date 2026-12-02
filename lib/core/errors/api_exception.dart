import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  factory ApiException.fromDioException(DioException error) {
    final body = error.response?.data;
    String? detail;
    if (body is Map && body['errors'] is List && (body['errors'] as List).isNotEmpty) {
      final first = (body['errors'] as List).first;
      if (first is Map && first['detail'] != null) detail = first['detail'].toString();
    }
    final code = error.response?.statusCode;
    if (detail != null && detail.trim().isNotEmpty) return ApiException(detail, statusCode: code);
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Check your internet and retry.');
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException('The request took too long. Please retry.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection. Check your connection and retry.');
      case DioExceptionType.badCertificate:
        return const ApiException('A secure connection could not be established.');
      case DioExceptionType.cancel:
        return const ApiException('The request was cancelled.');
      case DioExceptionType.badResponse:
        if (code == 406) return ApiException('The server cannot provide the requested response format.', statusCode: code);
        if (code != null && code >= 500) return ApiException('Kitsu is having a problem. Please try again later.', statusCode: code);
        return ApiException('The request failed (HTTP ${code ?? 'unknown'}).', statusCode: code);
      case DioExceptionType.unknown:
        return const ApiException('Could not reach Kitsu. Check your internet and retry.');
    }
  }

  @override
  String toString() => message;
}
