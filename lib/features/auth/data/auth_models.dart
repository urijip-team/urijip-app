/// 로그인한 회원 (`POST /api/auth/login` 응답의 `user`).
class LoginUser {
  const LoginUser({
    required this.id,
    required this.name,
    required this.hasFamily,
  });

  factory LoginUser.fromJson(Map<String, dynamic> json) => LoginUser(
    id: json['id'] as int,
    name: json['name'] as String,
    hasFamily: json['hasFamily'] as bool,
  );

  final int id;
  final String name;

  /// 가족에 속해 있는지. 없으면 가족 만들기·참여 화면으로 보낸다.
  final bool hasFamily;
}

/// `POST /api/auth/login` 응답.
class LoginResult {
  const LoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    user: LoginUser.fromJson(json['user'] as Map<String, dynamic>),
  );

  final String accessToken;
  final String refreshToken;
  final LoginUser user;
}
