import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/calendar/application/calendar_providers.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/presentation/month_grid.dart';

/// 캘린더 탭: 달력과 고른 날의 일정·생일.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDayProvider);
    final month = DateTime(selected.year, selected.month);
    final monthly = ref.watch(monthlyScheduleProvider(month));
    final now = DateTime.now();
    final data = monthly.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('캘린더'),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/calendar/todos'),
            icon: const Icon(Icons.checklist),
            label: const Text('할 일'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: '일정 추가',
        onPressed: () => context.go(
          Uri(
            path: '/calendar/schedule',
            queryParameters: {
              'date': selected.toIso8601String().substring(0, 10),
            },
          ).toString(),
        ),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: '이전 달',
                icon: const Icon(Icons.chevron_left),
                onPressed: () =>
                    ref.read(selectedDayProvider.notifier).moveMonth(-1),
              ),
              Text(
                '${month.year}년 ${month.month}월',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: '다음 달',
                icon: const Icon(Icons.chevron_right),
                onPressed: () =>
                    ref.read(selectedDayProvider.notifier).moveMonth(1),
              ),
            ],
          ),
          MonthGrid(
            month: month,
            selected: selected,
            today: DateTime(now.year, now.month, now.day),
            hasEvents: (day) =>
                data != null &&
                (data.schedulesOn(day).isNotEmpty ||
                    data.birthdaysOn(day).isNotEmpty),
            onSelect: ref.read(selectedDayProvider.notifier).select,
          ),
          const Divider(),
          ...monthly.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (_, _) => [
              ListTile(
                title: const Text('일정을 불러오지 못했습니다.'),
                trailing: TextButton(
                  onPressed: () =>
                      ref.invalidate(monthlyScheduleProvider(month)),
                  child: const Text('다시 시도'),
                ),
              ),
            ],
            data: (value) => _dayItems(context, value, selected),
          ),
        ],
      ),
    );
  }

  List<Widget> _dayItems(
    BuildContext context,
    MonthlySchedule month,
    DateTime day,
  ) {
    final birthdays = month.birthdaysOn(day);
    final schedules = month.schedulesOn(day);
    if (birthdays.isEmpty && schedules.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('일정이 없습니다.')),
        ),
      ];
    }
    return [
      for (final birthday in birthdays)
        ListTile(
          leading: const Icon(Icons.cake_outlined),
          title: Text('${birthday.name} 생일'),
        ),
      for (final schedule in schedules)
        ScheduleTile(
          schedule: schedule,
          onTap: () => context.go('/calendar/schedule', extra: schedule),
        ),
    ];
  }
}

/// 일정 한 줄: 제목과 시간.
class ScheduleTile extends StatelessWidget {
  const ScheduleTile({super.key, required this.schedule, this.onTap});

  final Schedule schedule;
  final VoidCallback? onTap;

  static String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.event),
      title: Text(schedule.title),
      subtitle: Text(
        schedule.allDay
            ? '하루 종일'
            : '${_time(schedule.startAt)} ~ ${_time(schedule.endAt)}',
      ),
      onTap: onTap,
    );
  }
}
