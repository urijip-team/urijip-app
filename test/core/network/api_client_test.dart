import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/network/api_exception.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  ApiClient clientWith(FakeAdapter adapter) =>
      ApiClient(Dio()..httpClientAdapter = adapter);

  test('응답의 data만 꺼내 바꾼다', () async {
    final client = clientWith(FakeAdapter((_) => (200, success({'id': 1}))));

    final id = await client.get(
      '/api/users/me',
      parse: (data) => (data! as Map)['id'] as int,
    );

    expect(id, 1);
  });

  test('실패 응답은 서버의 에러 코드로 ApiException을 던진다', () async {
    final client = clientWith(
      FakeAdapter(
        (_) => (403, failure('FAMILY_NOT_MEMBER', '해당 가족의 멤버가 아닙니다.')),
      ),
    );

    expect(
      client.get('/api/families/1', parse: (_) {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'FAMILY_NOT_MEMBER')
            .having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
  });
}
