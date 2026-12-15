import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_schedule_repository.dart';
import 'calendar_screen_test.dart' show openCalendar, scheduleToday;

Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, '저장'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('새 일정을 참여자와 함께 만들면 달력에 보인다', (tester) async {
    final repository = FakeScheduleRepository();
    await openCalendar(tester, repository);

    await tester.tap(find.byTooltip('일정 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '제목'), '장보기');
    await tester.tap(find.widgetWithText(FilterChip, '엄마'));
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(repository.calls, contains('create 장보기'));
    expect(repository.schedules.single.participantIds, [1]);
    expect(find.text('장보기'), findsOneWidget);
    expect(find.text('09:00 ~ 10:00'), findsOneWidget);
  });

  testWidgets('하루 종일이면 0시부터 23:59까지로 보낸다', (tester) async {
    final repository = FakeScheduleRepository();
    await openCalendar(tester, repository);

    await tester.tap(find.byTooltip('일정 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '제목'), '소풍');
    await tester.tap(find.text('하루 종일'));
    await tester.pumpAndSettle();
    await tapSave(tester);

    final schedule = repository.schedules.single;
    expect((schedule.startAt.hour, schedule.startAt.minute), (0, 0));
    expect((schedule.endAt.hour, schedule.endAt.minute), (23, 59));
    expect(find.text('하루 종일'), findsOneWidget);
  });

  testWidgets('일정을 눌러 고치거나 지운다', (tester) async {
    final repository = FakeScheduleRepository(
      schedules: [scheduleToday(1, '병원', 9)],
    );
    await openCalendar(tester, repository);

    await tester.tap(find.text('병원'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '병원'), '치과');
    await tapSave(tester);

    expect(find.text('치과'), findsOneWidget);

    await tester.tap(find.text('치과'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(repository.calls, containsAllInOrder(['update 1 치과', 'delete 1']));
    expect(find.text('일정이 없습니다.'), findsOneWidget);
  });
}
