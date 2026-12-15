import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/jwt.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/profile/data/profile_repository.dart';

/// 내 회원 id. 로그인 응답에 있으면 그것을, 없으면(앱을 다시 켠 경우) Access 토큰에서 읽는다.
final myUserIdProvider = FutureProvider<int?>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth is! Authenticated) {
    return null;
  }
  final fromLogin = auth.user?.id;
  if (fromLogin != null) {
    return fromLogin;
  }
  final token = await ref.read(tokenStorageProvider).readAccessToken();
  return token == null ? null : userIdFromJwt(token);
});

final myProfileControllerProvider =
    AsyncNotifierProvider.autoDispose<MyProfileController, Profile?>(
      MyProfileController.new,
    );

/// 내 프로필. 로그인하지 않았으면 `null`.
class MyProfileController extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final userId = await ref.watch(myUserIdProvider.future);
    if (userId == null) {
      return null;
    }
    return ref.read(profileRepositoryProvider).get(userId);
  }

  /// 바꾼 항목만 보낸다.
  Future<void> save({
    String? name,
    DateTime? birthday,
    String? statusMessage,
  }) async {
    state = AsyncData(
      await ref
          .read(profileRepositoryProvider)
          .updateMe(
            name: name,
            birthday: birthday,
            statusMessage: statusMessage,
          ),
    );
  }
}
