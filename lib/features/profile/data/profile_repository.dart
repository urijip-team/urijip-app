import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(apiClientProvider)),
);

/// 프로필 (`ProfileResponse`).
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.profileImageUrl,
    required this.birthday,
    required this.statusMessage,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] as int,
    name: json['name'] as String,
    profileImageUrl: json['profileImageUrl'] as String?,
    birthday: switch (json['birthday']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    statusMessage: json['statusMessage'] as String?,
  );

  final int id;
  final String name;
  final String? profileImageUrl;

  /// 날짜만 쓴다(시간은 0시).
  final DateTime? birthday;
  final String? statusMessage;
}

/// 프로필·탈퇴 API.
class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  static Profile _profile(Object? data) =>
      Profile.fromJson(data! as Map<String, dynamic>);

  /// `GET /api/users/{userId}`
  Future<Profile> get(int userId) =>
      _api.get('/api/users/$userId', parse: _profile);

  /// `PATCH /api/users/me`. `null`인 항목은 보내지 않아 그대로 둔다.
  Future<Profile> updateMe({
    String? name,
    DateTime? birthday,
    String? statusMessage,
  }) => _api.patch(
    '/api/users/me',
    body: {
      'name': ?name,
      if (birthday != null) 'birthday': _date(birthday),
      'statusMessage': ?statusMessage,
    },
    parse: _profile,
  );

  /// `DELETE /api/users/me`. 탈퇴한다.
  Future<void> withdraw() => _api.delete('/api/users/me', parse: (_) {});

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
