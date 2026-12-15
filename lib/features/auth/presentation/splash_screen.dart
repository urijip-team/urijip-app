import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';

/// 저장된 토큰과 내 가족을 확인하는 동안 보이는 화면.
/// 가족을 불러오지 못했으면 다시 시도할 수 있게 한다.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = ref.watch(familyControllerProvider);
    return Scaffold(
      body: Center(
        child: family.hasError && !family.isLoading
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('정보를 불러오지 못했습니다.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(familyControllerProvider),
                    child: const Text('다시 시도'),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
