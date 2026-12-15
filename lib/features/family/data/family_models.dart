/// 가족 (`FamilyResponse`).
class Family {
  const Family({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.suspended,
  });

  factory Family.fromJson(Map<String, dynamic> json) => Family(
    id: json['id'] as int,
    name: json['name'] as String,
    inviteCode: json['inviteCode'] as String,
    suspended: json['status'] == 'SUSPENDED',
  );

  final int id;
  final String name;

  /// 다른 가족을 초대할 때 알려 주는 코드.
  final String inviteCode;

  /// 관리자가 정지한 가족. SOS와 위치 공유만 쓸 수 있다.
  final bool suspended;
}

enum FamilyRole { owner, member }

/// 가족 멤버 (`FamilyMemberResponse`).
class FamilyMember {
  const FamilyMember({
    required this.userId,
    required this.name,
    required this.profileImageUrl,
    required this.nickname,
    required this.role,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
    userId: json['userId'] as int,
    name: json['name'] as String,
    profileImageUrl: json['profileImageUrl'] as String?,
    nickname: json['nickname'] as String?,
    role: json['role'] == 'OWNER' ? FamilyRole.owner : FamilyRole.member,
  );

  final int userId;
  final String name;
  final String? profileImageUrl;

  /// 가족 안에서 부르는 이름(예: 엄마). 없으면 [name]을 보여 준다.
  final String? nickname;
  final FamilyRole role;

  String get displayName => nickname ?? name;
}
