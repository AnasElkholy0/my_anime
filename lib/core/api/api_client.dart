import 'package:dio/dio.dart';

import '../errors/api_exception.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'https://kitsu.app/api/edge',
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 12),
    headers: const {'Accept': 'application/vnd.api+json', 'Content-Type': 'application/vnd.api+json'},
  ));

  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await dio.get(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } catch (_) {
      throw const ApiException('The server returned an unexpected response. Please try again.');
    }
  }
}
