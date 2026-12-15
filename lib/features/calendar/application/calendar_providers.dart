import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// 달력에서 고른 날. 처음에는 오늘이다.
final selectedDayProvider = NotifierProvider<SelectedDay, DateTime>(
  SelectedDay.new,
);

class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() => _today();

  void select(DateTime day) => state = DateTime(day.year, day.month, day.day);

  /// [months]만큼 다른 달로 옮기고 그 달의 1일을 고른다.
  void moveMonth(int months) =>
      state = DateTime(state.year, state.month + months);
}

/// 그 달(1일)의 일정과 생일.
final monthlyScheduleProvider = FutureProvider.autoDispose
    .family<MonthlySchedule, DateTime>((ref, month) async {
      final family = await ref.watch(familyControllerProvider.future);
      if (family == null) {
        return const MonthlySchedule(schedules: [], birthdays: []);
      }
      return ref.read(scheduleRepositoryProvider).getMonthly(family.id, month);
    });
