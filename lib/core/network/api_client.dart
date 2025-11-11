import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio) {
    _dio.options.baseUrl = ApiEndpoints.baseUrl;
    _dio.options.headers = {'Content-Type': 'application/json'};
  }

  Future<Response> post(String endpoint, Map<String, dynamic> data,
      {Map<String, String>? headers}) async {
    final response = await _dio.post(
      endpoint,
      data: data,
      options: Options(headers: headers),
    );
    return response;
  }
}
