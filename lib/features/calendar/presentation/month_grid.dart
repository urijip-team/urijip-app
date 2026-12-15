import 'package:material_ui/material_ui.dart';

/// 한 달 달력. 일요일부터 시작하고, 일정이나 생일이 있는 날에 점을 찍는다.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.today,
    required this.hasEvents,
    required this.onSelect,
  });

  /// 보여 줄 달(1일).
  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) hasEvents;
  final ValueChanged<DateTime> onSelect;

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // DateTime.weekday: 월=1 … 일=7. 일요일을 0칸으로 맞춘다.
    final leading = DateTime(month.year, month.month).weekday % 7;
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();

    Color? weekdayColor(int column) => switch (column) {
      0 => scheme.error,
      6 => scheme.primary,
      _ => null,
    };

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    _weekdays[i],
                    style: TextStyle(color: weekdayColor(i)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(child: _cell(context, row * 7 + column - leading + 1)),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int dayNumber) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 48);
    }
    final scheme = Theme.of(context).colorScheme;
    final day = DateTime(month.year, month.month, dayNumber);
    final isSelected = _sameDay(day, selected);
    final isToday = _sameDay(day, today);
    return InkWell(
      onTap: () => onSelect(day),
      customBorder: const CircleBorder(),
      child: SizedBox(
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? scheme.primary : null,
                border: isToday && !isSelected
                    ? Border.all(color: scheme.primary)
                    : null,
              ),
              child: Text(
                '$dayNumber',
                style: TextStyle(color: isSelected ? scheme.onPrimary : null),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasEvents(day) ? scheme.tertiary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
