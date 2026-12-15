import 'package:dio/dio.dart';
import 'package:urijip_app/core/storage/token_storage.dart';

/// 저장된 Access 토큰을 모든 요청에 붙인다.
///
/// [QueuedInterceptor]라 요청이 동시에 와도 하나씩 처리한다.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.tokenStorage});

  final TokenStorage tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await tokenStorage.readAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }
}
