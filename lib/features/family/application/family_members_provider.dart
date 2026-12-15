import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

/// 내 가족의 멤버. 방장이 먼저 오고, 그다음은 서버가 준 순서다.
final familyMembersProvider = FutureProvider.autoDispose<List<FamilyMember>>((
  ref,
) async {
  final family = await ref.watch(familyControllerProvider.future);
  if (family == null) {
    return const [];
  }
  final members = await ref
      .read(familyRepositoryProvider)
      .getMembers(family.id);
  return [
    ...members.where((m) => m.role == FamilyRole.owner),
    ...members.where((m) => m.role != FamilyRole.owner),
  ];
});
