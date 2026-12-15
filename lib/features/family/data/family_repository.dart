import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/family/data/family_models.dart';

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(ref.watch(apiClientProvider)),
);

/// 가족 API.
class FamilyRepository {
  FamilyRepository(this._api);

  final ApiClient _api;

  static Family _family(Object? data) =>
      Family.fromJson(data! as Map<String, dynamic>);

  /// `GET /api/families/me`. 가족이 없으면 `FAMILY_NOT_FOUND`(404)를 던진다.
  Future<Family> getMyFamily() => _api.get('/api/families/me', parse: _family);

  /// `POST /api/families`. 만든 사람이 방장이 된다.
  Future<Family> create(String name) =>
      _api.post('/api/families', body: {'name': name}, parse: _family);

  /// `POST /api/families/join`
  Future<Family> join(String inviteCode) => _api.post(
    '/api/families/join',
    body: {'inviteCode': inviteCode},
    parse: _family,
  );

  /// `GET /api/families/{familyId}/members`
  Future<List<FamilyMember>> getMembers(int familyId) => _api.get(
    '/api/families/$familyId/members',
    parse: (data) => (data! as List)
        .map((json) => FamilyMember.fromJson(json as Map<String, dynamic>))
        .toList(),
  );

  /// `POST /api/families/{familyId}/invite-code`. 방장만 새 코드를 받을 수 있다.
  Future<Family> reissueInviteCode(int familyId) =>
      _api.post('/api/families/$familyId/invite-code', parse: _family);

  /// `PATCH /api/families/{familyId}/members/me`. 가족 안에서 불릴 이름을 바꾼다.
  /// `null`을 보내면 지워져 원래 이름으로 보인다.
  Future<void> changeMyNickname(int familyId, String? nickname) => _api.patch(
    '/api/families/$familyId/members/me',
    body: {'nickname': nickname},
    parse: (_) {},
  );
}
