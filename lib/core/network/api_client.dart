import 'package:dio/dio.dart';
import 'package:urijip_app/core/config/env.dart';
import 'package:urijip_app/core/network/api_exception.dart';

/// 서버 API를 부르는 클라이언트.
///
/// 응답의 `data`만 [parse]로 바꿔 돌려주고, 실패하면 [ApiException]을 던진다.
class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  static Dio createDio() => Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
  }) => _send('GET', path, query: query, parse: parse);

  Future<T> post<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
  }) => _send('POST', path, body: body, parse: parse);

  Future<T> patch<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
  }) => _send('PATCH', path, body: body, parse: parse);

  Future<T> delete<T>(String path, {required T Function(Object? data) parse}) =>
      _send('DELETE', path, parse: parse);

  Future<T> _send<T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
  }) async {
    try {
      final response = await dio.request<Map<String, dynamic>>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return parse(response.data?['data']);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}

/// 서버의 에러 응답을 [ApiException]으로 바꾼다.
ApiException toApiException(DioException e) {
  final body = e.response?.data;
  if (body is Map && body['error'] is Map) {
    final error = body['error'] as Map;
    return ApiException(
      code: error['code'] as String,
      message: error['message'] as String,
      statusCode: e.response?.statusCode,
    );
  }
  return ApiException(
    code: 'NETWORK_ERROR',
    message: '서버에 연결할 수 없습니다.',
    statusCode: e.response?.statusCode,
  );
}
