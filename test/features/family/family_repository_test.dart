import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  FamilyRepository repositoryWith(FakeAdapter adapter) =>
      FamilyRepository(ApiClient(Dio()..httpClientAdapter = adapter));

  test('초대 코드로 참여하고 가족을 받는다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'id': 3,
          'name': '우리 가족',
          'inviteCode': 'AB12CD',
          'status': 'ACTIVE',
        }),
      ),
    );

    final family = await repositoryWith(adapter).join('AB12CD');

    expect(adapter.requests.single.path, '/api/families/join');
    expect(adapter.requests.single.data, {'inviteCode': 'AB12CD'});
    expect(family.name, '우리 가족');
    expect(family.suspended, isFalse);
  });

  test('멤버의 역할과 부르는 이름을 읽는다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success([
          {
            'userId': 1,
            'name': '김엄마',
            'profileImageUrl': null,
            'nickname': '엄마',
            'role': 'OWNER',
          },
          {
            'userId': 2,
            'name': '김아이',
            'profileImageUrl': null,
            'nickname': null,
            'role': 'MEMBER',
          },
        ]),
      ),
    );

    final members = await repositoryWith(adapter).getMembers(3);

    expect(adapter.requests.single.path, '/api/families/3/members');
    expect(members.map((m) => (m.displayName, m.role)), [
      ('엄마', FamilyRole.owner),
      ('김아이', FamilyRole.member),
    ]);
  });

  test('가족이 없으면 FAMILY_NOT_FOUND를 던진다', () async {
    final adapter = FakeAdapter(
      (_) => (404, failure('FAMILY_NOT_FOUND', '참여한 가족이 없습니다')),
    );

    expect(
      repositoryWith(adapter).getMyFamily(),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'FAMILY_NOT_FOUND'),
      ),
    );
  });
}
