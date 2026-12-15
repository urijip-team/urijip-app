import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

final familyControllerProvider =
    AsyncNotifierProvider<FamilyController, Family?>(FamilyController.new);

/// 내 가족. 로그인하지 않았거나 가족이 없으면 `null`이다.
///
/// 로그인 상태가 바뀌면 다시 불러온다.
class FamilyController extends AsyncNotifier<Family?> {
  @override
  Future<Family?> build() async {
    final auth = ref.watch(authControllerProvider);
    if (auth is! Authenticated) {
      return null;
    }
    // 로그인 응답이 가족이 없다고 했으면 부르지 않는다.
    if (auth.user?.hasFamily == false) {
      return null;
    }
    try {
      return await ref.read(familyRepositoryProvider).getMyFamily();
    } on ApiException catch (e) {
      if (e.code == 'FAMILY_NOT_FOUND') {
        return null;
      }
      rethrow;
    }
  }

  /// 가족을 만들고 방장이 된다.
  Future<void> create(String name) async {
    state = AsyncData(await ref.read(familyRepositoryProvider).create(name));
  }

  /// 초대 코드로 참여한다.
  Future<void> join(String inviteCode) async {
    state = AsyncData(
      await ref.read(familyRepositoryProvider).join(inviteCode),
    );
  }

  /// 새 초대 코드를 받는다. 방장만 할 수 있다.
  Future<void> reissueInviteCode() async {
    final family = state.value;
    if (family == null) {
      return;
    }
    state = AsyncData(
      await ref.read(familyRepositoryProvider).reissueInviteCode(family.id),
    );
  }
}
