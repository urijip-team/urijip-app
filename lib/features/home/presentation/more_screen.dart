import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';

/// 더보기 탭. 프로필, 알림 설정, 용돈, 문의 등을 여기에 붙인다.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('더보기')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('내 프로필'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/more/profile'),
          ),
          ListTile(
            leading: const Icon(Icons.family_restroom),
            title: const Text('우리 가족'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/more/family'),
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: const Text('공지사항'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/more/notices'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('알림 설정'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/more/notification-settings'),
          ),
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: const Text('1:1 문의'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/more/inquiries'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('로그아웃'),
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
