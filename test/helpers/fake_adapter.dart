import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// 요청마다 [handler]가 정한 응답을 돌려주는 가짜 HTTP 어댑터.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final (int, Map<String, dynamic>) Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> success(Object? data) => {
  'success': true,
  'data': data,
  'error': null,
};

Map<String, dynamic> failure(String code, String message) => {
  'success': false,
  'data': null,
  'error': {'code': code, 'message': message},
};
