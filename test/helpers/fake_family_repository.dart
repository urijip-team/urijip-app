import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

const testFamily = Family(
  id: 3,
  name: '우리 가족',
  inviteCode: 'AB12CD',
  suspended: false,
);

/// 내 가족이 [myFamily]인 가짜 저장소. `null`이면 가족이 없다(FAMILY_NOT_FOUND).
class FakeFamilyRepository implements FamilyRepository {
  FakeFamilyRepository([this.myFamily = testFamily]);

  Family? myFamily;
  int getMyFamilyCount = 0;
  final calls = <String>[];

  /// 만들기·참여·초대 코드 재발급이 이 예외로 실패하게 한다.
  ApiException? error;

  List<FamilyMember> members = const [
    FamilyMember(
      userId: 2,
      name: '김아이',
      profileImageUrl: null,
      nickname: null,
      role: FamilyRole.member,
    ),
    FamilyMember(
      userId: 1,
      name: '김엄마',
      profileImageUrl: null,
      nickname: '엄마',
      role: FamilyRole.owner,
    ),
  ];

  @override
  Future<Family> getMyFamily() async {
    getMyFamilyCount++;
    final family = myFamily;
    if (family == null) {
      throw const ApiException(
        code: 'FAMILY_NOT_FOUND',
        message: '참여한 가족이 없습니다',
        statusCode: 404,
      );
    }
    return family;
  }

  @override
  Future<Family> create(String name) async {
    calls.add('create $name');
    if (error != null) {
      throw error!;
    }
    return myFamily = Family(
      id: 4,
      name: name,
      inviteCode: 'NEW123',
      suspended: false,
    );
  }

  @override
  Future<Family> join(String inviteCode) async {
    calls.add('join $inviteCode');
    if (error != null) {
      throw error!;
    }
    return myFamily = testFamily;
  }

  @override
  Future<List<FamilyMember>> getMembers(int familyId) async => members;

  @override
  Future<Family> reissueInviteCode(int familyId) async {
    calls.add('reissue $familyId');
    if (error != null) {
      throw error!;
    }
    return myFamily = Family(
      id: familyId,
      name: myFamily!.name,
      inviteCode: 'ZZ9999',
      suspended: false,
    );
  }

  @override
  Future<void> changeMyNickname(int familyId, String? nickname) async {
    calls.add('nickname $familyId $nickname');
    members = [
      for (final m in members)
        m.userId == 2
            ? FamilyMember(
                userId: m.userId,
                name: m.name,
                profileImageUrl: null,
                nickname: nickname,
                role: m.role,
              )
            : m,
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
