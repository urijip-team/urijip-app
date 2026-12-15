import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/profile/data/profile_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  test('바꾼 항목만 보내고, 생일은 날짜만 보낸다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'id': 1,
          'name': '엄마',
          'profileImageUrl': null,
          'birthday': '1985-03-09',
          'statusMessage': null,
        }),
      ),
    );
    final repository = ProfileRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final profile = await repository.updateMe(birthday: DateTime(1985, 3, 9));

    expect(adapter.requests.single.path, '/api/users/me');
    expect(adapter.requests.single.data, {'birthday': '1985-03-09'});
    expect(profile.birthday, DateTime(1985, 3, 9));
  });
}
