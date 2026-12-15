import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/calendar/application/todos_controller.dart';
import 'package:urijip_app/features/family/application/family_members_provider.dart';

/// 할 일 추가 시트: 제목, 담당자(없으면 누구나), 마감일.
Future<void> showTodoFormSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  builder: (context) => const _TodoFormSheet(),
);

class _TodoFormSheet extends ConsumerStatefulWidget {
  const _TodoFormSheet();

  @override
  ConsumerState<_TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends ConsumerState<_TodoFormSheet> {
  final _title = TextEditingController();
  int? _assigneeId;
  DateTime? _dueDate;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = '할 일을 입력해 주세요.');
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await ref
          .read(todosControllerProvider.notifier)
          .add(title: title, assigneeId: _assigneeId, dueDate: _dueDate);
      if (mounted) {
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(familyMembersProvider).value ?? const [];
    final dueDate = _dueDate;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            maxLength: 50,
            decoration: InputDecoration(labelText: '할 일', errorText: _error),
          ),
          DropdownButtonFormField<int?>(
            initialValue: _assigneeId,
            decoration: const InputDecoration(labelText: '담당자'),
            items: [
              const DropdownMenuItem(child: Text('누구나')),
              for (final member in members)
                DropdownMenuItem(
                  value: member.userId,
                  child: Text(member.displayName),
                ),
            ],
            onChanged: (value) => setState(() => _assigneeId = value),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('마감일'),
            trailing: Text(dueDate == null ? '없음' : formatDate(dueDate)),
            onTap: _pickDue,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
}
