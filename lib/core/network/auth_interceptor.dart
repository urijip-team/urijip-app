import 'package:dio/dio.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/storage/token_storage.dart';

/// 저장된 Access 토큰을 모든 요청에 붙이고, 만료되면(`TOKEN_EXPIRED`) 재발급받아 한 번 다시 보낸다.
///
/// [QueuedInterceptor]라 요청이 동시에 만료돼도 재발급은 한 번만 한다.
/// 재발급까지 실패하면 토큰을 지우고 [onSessionExpired]를 부른다.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStorage,
    required this.onSessionExpired,
    Dio? reissueDio,
  }) : reissueDio = reissueDio ?? Dio(dio.options.copyWith());

  /// 다시 보낼 때 쓰는 [Dio]. 이 인터셉터가 붙은 인스턴스다.
  final Dio dio;

  /// 재발급 요청에 쓰는 [Dio]. 인터셉터가 없어 재발급 요청이 다시 걸리지 않는다.
  final Dio reissueDio;
  final TokenStorage tokenStorage;
  final void Function() onSessionExpired;

  static const _retriedKey = 'authRetried';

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

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (toApiException(err).code != 'TOKEN_EXPIRED' ||
        options.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    final String? accessToken;
    try {
      accessToken = await _freshAccessToken(options);
    } on DioException catch (e) {
      // 서버가 재발급을 거절했을 때(401 INVALID_TOKEN, 403 USER_SUSPENDED)만 로그아웃한다.
      // 네트워크 오류는 그대로 넘긴다.
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        await _expireSession();
      }
      handler.next(err);
      return;
    }
    if (accessToken == null) {
      await _expireSession();
      handler.next(err);
      return;
    }

    options.extra[_retriedKey] = true;
    options.headers['Authorization'] = 'Bearer $accessToken';
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _expireSession() async {
    await tokenStorage.clear();
    onSessionExpired();
  }

  /// 앞선 요청이 이미 재발급했으면 그 토큰을 쓰고, 아니면 재발급받는다.
  /// Refresh 토큰이 없으면 `null`이다.
  Future<String?> _freshAccessToken(RequestOptions failed) async {
    final saved = await tokenStorage.readAccessToken();
    if (saved != null && failed.headers['Authorization'] != 'Bearer $saved') {
      return saved;
    }

    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null) {
      return null;
    }
    final response = await reissueDio.post<Map<String, dynamic>>(
      '/api/auth/reissue',
      data: {'refreshToken': refreshToken},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    final accessToken = data['accessToken'] as String;
    await tokenStorage.save(
      accessToken: accessToken,
      refreshToken: data['refreshToken'] as String,
    );
    return accessToken;
  }
}
