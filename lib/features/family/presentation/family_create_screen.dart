import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/presentation/single_field_form.dart';

/// 가족 만들기. 만든 사람이 방장이 된다.
class FamilyCreateScreen extends ConsumerWidget {
  const FamilyCreateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleFieldForm(
      title: '가족 만들기',
      description: '가족을 만들면 초대 코드가 생겨요. 코드를 가족에게 알려 주세요.',
      label: '가족 이름',
      maxLength: 20,
      submitLabel: '만들기',
      onSubmit: (name) =>
          ref.read(familyControllerProvider.notifier).create(name),
    );
  }
}
