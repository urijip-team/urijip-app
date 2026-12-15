import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/calendar/application/calendar_providers.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/application/family_members_provider.dart';

/// 일정 만들기·고치기. [schedule]이 있으면 고친다.
class ScheduleFormScreen extends ConsumerStatefulWidget {
  const ScheduleFormScreen({super.key, required this.day, this.schedule});

  /// 새 일정의 날짜.
  final DateTime day;
  final Schedule? schedule;

  @override
  ConsumerState<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends ConsumerState<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.schedule?.title);
  late final _memo = TextEditingController(text: widget.schedule?.memo);
  late bool _allDay = widget.schedule?.allDay ?? false;
  late DateTime _start =
      widget.schedule?.startAt ??
      DateTime(widget.day.year, widget.day.month, widget.day.day, 9);
  late DateTime _end =
      widget.schedule?.endAt ?? _start.add(const Duration(hours: 1));
  late final Set<int> _participants = {...?widget.schedule?.participantIds};
  String? _error;
  bool _saving = false;

  bool get _editing => widget.schedule != null;

  @override
  void dispose() {
    _title.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || _allDay || !mounted) {
      return date;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickStart() async {
    final picked = await _pick(_start);
    if (picked == null) {
      return;
    }
    setState(() {
      // 길이를 유지한 채 옮긴다.
      _end = picked.add(_end.difference(_start));
      _start = picked;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await _pick(_end);
    if (picked != null) {
      setState(() => _end = picked);
    }
  }

  /// 하루 종일이면 시작일 0시부터 종료일 23:59까지로 보낸다.
  ScheduleDraft _draft() {
    final start = _allDay
        ? DateTime(_start.year, _start.month, _start.day)
        : _start;
    final end = _allDay
        ? DateTime(_end.year, _end.month, _end.day, 23, 59)
        : _end;
    return ScheduleDraft(
      title: _title.text.trim(),
      memo: _memo.text.trim(),
      startAt: start,
      endAt: end,
      allDay: _allDay,
      participantIds: _participants.toList()..sort(),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final draft = _draft();
    if (draft.endAt.isBefore(draft.startAt)) {
      setState(() => _error = '종료 시간은 시작 시간보다 빠를 수 없습니다.');
      return;
    }
    await _run(() async {
      final repository = ref.read(scheduleRepositoryProvider);
      final schedule = widget.schedule;
      if (schedule == null) {
        final family = await ref.read(familyControllerProvider.future);
        await repository.create(family!.id, draft);
      } else {
        await repository.update(schedule.id, draft);
      }
    });
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일정 삭제'),
        content: const Text('이 일정을 지울까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _run(
        () => ref.read(scheduleRepositoryProvider).delete(widget.schedule!.id),
      );
    }
  }

  /// 저장·삭제하고 달력으로 돌아간다. 실패하면 서버의 메시지를 보여 준다.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await action();
      ref.invalidate(monthlyScheduleProvider);
      if (mounted) {
        context.go('/calendar');
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _label(DateTime value) {
    if (_allDay) {
      return formatDate(value);
    }
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${formatDate(value)} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(familyMembersProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? '일정 고치기' : '새 일정'),
        actions: [
          if (_editing)
            IconButton(
              tooltip: '삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
          // 목록 아래에 두면 하단 탭 바에 가려질 수 있어 위에 둔다.
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('저장'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: '제목'),
              maxLength: 50,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? '제목을 입력해 주세요.' : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('하루 종일'),
              value: _allDay,
              onChanged: (value) => setState(() => _allDay = value),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('시작'),
              trailing: Text(_label(_start)),
              onTap: _pickStart,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('종료'),
              trailing: Text(_label(_end)),
              onTap: _pickEnd,
            ),
            const SizedBox(height: 8),
            Text('참여자 (고르지 않으면 가족 모두)'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final member in members)
                  FilterChip(
                    label: Text(member.displayName),
                    selected: _participants.contains(member.userId),
                    onSelected: (on) => setState(
                      () => on
                          ? _participants.add(member.userId)
                          : _participants.remove(member.userId),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _memo,
              decoration: const InputDecoration(labelText: '메모'),
              minLines: 2,
              maxLines: 6,
              maxLength: 1000,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
