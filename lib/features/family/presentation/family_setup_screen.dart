import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';

/// 가족이 없을 때 보여 주는 화면. 가족을 만들거나 초대 코드로 참여한다.
class FamilySetupScreen extends ConsumerWidget {
  const FamilySetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            child: const Text('로그아웃'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('가족과 함께 시작해요', style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                '가족을 새로 만들거나, 가족에게 받은 초대 코드로 참여하세요.',
                style: textTheme.bodyMedium,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => context.go('/family-setup/create'),
                child: const Text('가족 만들기'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/family-setup/join'),
                child: const Text('초대 코드로 참여하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
