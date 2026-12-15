import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';

/// 메모리에 일정을 두는 가짜 저장소. 생일은 [birthdays]를 그대로 준다.
class FakeScheduleRepository implements ScheduleRepository {
  FakeScheduleRepository({
    List<Schedule> schedules = const [],
    this.birthdays = const [],
  }) : schedules = [...schedules];

  final List<Schedule> schedules;
  final List<Birthday> birthdays;
  final calls = <String>[];
  int _nextId = 100;

  @override
  Future<MonthlySchedule> getMonthly(int familyId, DateTime month) async {
    calls.add('month ${month.year}-${month.month}');
    return MonthlySchedule(
      schedules: [
        for (final s in schedules)
          if ((s.startAt.year, s.startAt.month) == (month.year, month.month) ||
              (s.endAt.year, s.endAt.month) == (month.year, month.month))
            s,
      ],
      birthdays: [
        for (final b in birthdays)
          if (b.date.month == month.month) b,
      ],
    );
  }

  Schedule _from(int id, ScheduleDraft draft) => Schedule(
    id: id,
    title: draft.title,
    memo: draft.memo.isEmpty ? null : draft.memo,
    startAt: draft.startAt,
    endAt: draft.endAt,
    allDay: draft.allDay,
    participantIds: draft.participantIds,
    createdBy: 1,
  );

  @override
  Future<Schedule> create(int familyId, ScheduleDraft draft) async {
    calls.add('create ${draft.title}');
    final schedule = _from(_nextId++, draft);
    schedules.add(schedule);
    return schedule;
  }

  @override
  Future<Schedule> update(int scheduleId, ScheduleDraft draft) async {
    calls.add('update $scheduleId ${draft.title}');
    final schedule = _from(scheduleId, draft);
    schedules
      ..removeWhere((s) => s.id == scheduleId)
      ..add(schedule);
    return schedule;
  }

  @override
  Future<void> delete(int scheduleId) async {
    calls.add('delete $scheduleId');
    schedules.removeWhere((s) => s.id == scheduleId);
  }
}
