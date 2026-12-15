import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/family/application/family_members_provider.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

/// 가족 안에서 불릴 이름(예: 엄마)을 바꾸는 창. 비우면 원래 이름으로 보인다.
Future<void> showNicknameDialog(
  BuildContext context,
  WidgetRef ref, {
  required int familyId,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  // 창이 닫히는 애니메이션 동안에도 입력칸이 남아 있으므로, 컨트롤러는 창이 갖는다.
  final nickname = await showDialog<String>(
    context: context,
    builder: (context) => const _NicknameDialog(),
  );
  if (nickname == null) {
    return;
  }
  try {
    await ref
        .read(familyRepositoryProvider)
        .changeMyNickname(familyId, nickname.isEmpty ? null : nickname);
    ref.invalidate(familyMembersProvider);
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}

class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog();

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('내 호칭 바꾸기'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
        decoration: const InputDecoration(
          labelText: '호칭',
          helperText: '비우면 이름으로 보여요.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('저장'),
        ),
      ],
    );
  }
}
