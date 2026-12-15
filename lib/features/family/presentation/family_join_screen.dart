import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/presentation/single_field_form.dart';

/// 가족에게 받은 초대 코드로 참여하기.
class FamilyJoinScreen extends ConsumerWidget {
  const FamilyJoinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleFieldForm(
      title: '초대 코드로 참여하기',
      description: '가족의 방장에게 받은 초대 코드를 입력하세요.',
      label: '초대 코드',
      textCapitalization: TextCapitalization.characters,
      submitLabel: '참여하기',
      onSubmit: (code) =>
          ref.read(familyControllerProvider.notifier).join(code),
    );
  }
}
