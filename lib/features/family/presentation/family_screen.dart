import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/application/family_members_provider.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/presentation/invite_code_tile.dart';
import 'package:urijip_app/features/family/presentation/nickname_dialog.dart';

/// 우리 가족: 가족 이름, 초대 코드, 멤버.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = ref.watch(familyControllerProvider).value;
    final members = ref.watch(familyMembersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(family?.name ?? '우리 가족'),
        actions: [
          if (family != null)
            IconButton(
              tooltip: '내 호칭 바꾸기',
              icon: const Icon(Icons.badge_outlined),
              onPressed: () =>
                  showNicknameDialog(context, ref, familyId: family.id),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(familyMembersProvider.future),
        child: ListView(
          children: [
            if (family != null && family.suspended)
              const ListTile(
                leading: Icon(Icons.block),
                title: Text('관리자가 정지한 가족입니다'),
                subtitle: Text('SOS와 위치 공유만 쓸 수 있습니다.'),
              ),
            if (family != null) InviteCodeTile(family: family),
            const Divider(),
            const ListTile(title: Text('멤버')),
            ...members.when(
              data: (list) => list.map(_MemberTile.new),
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, _) => [
                ListTile(
                  title: const Text('멤버를 불러오지 못했습니다.'),
                  trailing: TextButton(
                    onPressed: () => ref.invalidate(familyMembersProvider),
                    child: const Text('다시 시도'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile(this.member);

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(member.displayName.characters.first)),
      title: Text(member.displayName),
      subtitle: member.nickname == null ? null : Text(member.name),
      trailing: member.role == FamilyRole.owner ? const Text('방장') : null,
    );
  }
}
