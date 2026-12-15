import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/auth_interceptor.dart';
import 'package:urijip_app/core/storage/token_storage.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  late TokenStorage tokenStorage;
  late int sessionExpiredCount;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'old-access',
      'refreshToken': 'old-refresh',
    });
    tokenStorage = TokenStorage();
    sessionExpiredCount = 0;
  });

  /// [api]는 일반 요청, [reissue]는 재발급 요청에 응답한다.
  (Dio, FakeAdapter, FakeAdapter) setUpDio({
    required (int, Map<String, dynamic>) Function(RequestOptions) api,
    required (int, Map<String, dynamic>) Function(RequestOptions) reissue,
  }) {
    final apiAdapter = FakeAdapter(api);
    final reissueAdapter = FakeAdapter(reissue);
    final dio = Dio()..httpClientAdapter = apiAdapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStorage: tokenStorage,
        onSessionExpired: () => sessionExpiredCount++,
        reissueDio: Dio()..httpClientAdapter = reissueAdapter,
      ),
    );
    return (dio, apiAdapter, reissueAdapter);
  }

  test('저장된 Access 토큰을 Authorization 헤더에 붙인다', () async {
    final (dio, apiAdapter, _) = setUpDio(
      api: (_) => (200, success(null)),
      reissue: (_) => fail('재발급하면 안 된다'),
    );

    await dio.get<dynamic>('/api/users/me');

    expect(
      apiAdapter.requests.single.headers['Authorization'],
      'Bearer old-access',
    );
  });

  test('TOKEN_EXPIRED면 재발급받아 새 토큰으로 다시 보낸다', () async {
    final (dio, apiAdapter, reissueAdapter) = setUpDio(
      api: (options) => options.headers['Authorization'] == 'Bearer new-access'
          ? (200, success('ok'))
          : (401, failure('TOKEN_EXPIRED', '토큰이 만료되었습니다')),
      reissue: (_) => (
        200,
        success({'accessToken': 'new-access', 'refreshToken': 'new-refresh'}),
      ),
    );

    final response = await dio.get<Map<String, dynamic>>('/api/users/me');

    expect(response.data!['data'], 'ok');
    expect(apiAdapter.requests, hasLength(2));
    expect(reissueAdapter.requests.single.data, {
      'refreshToken': 'old-refresh',
    });
    expect(await tokenStorage.readAccessToken(), 'new-access');
    expect(await tokenStorage.readRefreshToken(), 'new-refresh');
  });

  test('재발급이 거절되면 토큰을 지우고 세션 만료를 알린다', () async {
    final (dio, _, _) = setUpDio(
      api: (_) => (401, failure('TOKEN_EXPIRED', '토큰이 만료되었습니다')),
      reissue: (_) => (401, failure('INVALID_TOKEN', '유효하지 않은 토큰입니다')),
    );

    await expectLater(
      dio.get<dynamic>('/api/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(sessionExpiredCount, 1);
    expect(await tokenStorage.readAccessToken(), isNull);
  });

  test('TOKEN_EXPIRED가 아닌 401은 재발급하지 않는다', () async {
    final (dio, _, reissueAdapter) = setUpDio(
      api: (_) => (401, failure('INVALID_TOKEN', '유효하지 않은 토큰입니다')),
      reissue: (_) => fail('재발급하면 안 된다'),
    );

    await expectLater(
      dio.get<dynamic>('/api/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(reissueAdapter.requests, isEmpty);
    expect(sessionExpiredCount, 0);
  });
}
