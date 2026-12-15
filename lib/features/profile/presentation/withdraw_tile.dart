import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/profile/data/profile_repository.dart';

/// 회원 탈퇴. 확인을 받고 탈퇴한 뒤 이 기기에서 로그아웃한다.
class WithdrawTile extends ConsumerWidget {
  const WithdrawTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Theme.of(context).colorScheme.error;

    Future<void> withdraw() async {
      final messenger = ScaffoldMessenger.of(context);
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('회원 탈퇴'),
          content: const Text('탈퇴하면 이 계정으로 다시 로그인할 수 없어요. 정말 탈퇴할까요?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('탈퇴', style: TextStyle(color: color)),
            ),
          ],
        ),
      );
      if (ok != true) {
        return;
      }
      try {
        await ref.read(profileRepositoryProvider).withdraw();
        await ref.read(authControllerProvider.notifier).forget();
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return ListTile(
      title: Text('회원 탈퇴', style: TextStyle(color: color)),
      onTap: withdraw,
    );
  }
}
