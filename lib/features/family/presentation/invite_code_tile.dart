import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/data/family_models.dart';

/// 초대 코드. 눌러서 복사하고, 방장은 새 코드로 바꿀 수 있다(서버가 방장인지 확인한다).
class InviteCodeTile extends ConsumerWidget {
  const InviteCodeTile({super.key, required this.family});

  final Family family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);

    Future<void> copy() async {
      await Clipboard.setData(ClipboardData(text: family.inviteCode));
      messenger.showSnackBar(const SnackBar(content: Text('초대 코드를 복사했어요.')));
    }

    Future<void> reissue() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('초대 코드 바꾸기'),
          content: const Text('새 코드를 만들면 지금 코드로는 참여할 수 없어요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('바꾸기'),
            ),
          ],
        ),
      );
      if (ok != true) {
        return;
      }
      try {
        await ref.read(familyControllerProvider.notifier).reissueInviteCode();
        messenger.showSnackBar(
          const SnackBar(content: Text('초대 코드를 새로 만들었어요.')),
        );
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return ListTile(
      title: const Text('초대 코드'),
      subtitle: Text(
        family.inviteCode,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      onTap: copy,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '복사',
            icon: const Icon(Icons.copy),
            onPressed: copy,
          ),
          IconButton(
            tooltip: '새 코드 만들기',
            icon: const Icon(Icons.refresh),
            onPressed: reissue,
          ),
        ],
      ),
    );
  }
}
