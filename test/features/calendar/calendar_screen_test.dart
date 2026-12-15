import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';
import '../../helpers/fake_schedule_repository.dart';

/// 오늘 [hour]시에 시작하는 1시간짜리 일정.
Schedule scheduleToday(int id, String title, int hour) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day, hour);
  return Schedule(
    id: id,
    title: title,
    memo: null,
    startAt: start,
    endAt: start.add(const Duration(hours: 1)),
    allDay: false,
    participantIds: const [],
    createdBy: 1,
  );
}

Future<void> openCalendar(
  WidgetTester tester,
  FakeScheduleRepository repository,
) async {
  FlutterSecureStorage.setMockInitialValues({
    'accessToken': 'access',
    'refreshToken': 'refresh',
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        scheduleRepositoryProvider.overrideWithValue(repository),
      ],
      child: const UrijipApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('캘린더').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('오늘의 일정을 시간순으로 보여 준다', (tester) async {
    await openCalendar(
      tester,
      FakeScheduleRepository(
        schedules: [scheduleToday(2, '저녁 약속', 18), scheduleToday(1, '병원', 9)],
      ),
    );

    expect(find.text('09:00 ~ 10:00'), findsOneWidget);
    final hospital = tester.getTopLeft(find.text('병원'));
    final dinner = tester.getTopLeft(find.text('저녁 약속'));
    expect(hospital.dy, lessThan(dinner.dy));
  });

  testWidgets('다른 날을 고르면 그날의 생일을 보여 준다', (tester) async {
    final now = DateTime.now();
    // 오늘이 아닌 이번 달의 날.
    final other = now.day == 1 ? 2 : 1;
    await openCalendar(
      tester,
      FakeScheduleRepository(
        birthdays: [
          Birthday(
            userId: 2,
            name: '김아이',
            date: DateTime(now.year, now.month, other),
          ),
        ],
      ),
    );

    expect(find.text('일정이 없습니다.'), findsOneWidget);

    await tester.tap(find.text('$other').first);
    await tester.pumpAndSettle();

    expect(find.text('김아이 생일'), findsOneWidget);
  });

  testWidgets('다음 달로 넘기면 그 달을 불러온다', (tester) async {
    final repository = FakeScheduleRepository();
    await openCalendar(tester, repository);

    await tester.tap(find.byTooltip('다음 달'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final next = DateTime(now.year, now.month + 1);
    expect(find.text('${next.year}년 ${next.month}월'), findsOneWidget);
    expect(repository.calls.last, 'month ${next.year}-${next.month}');
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
  });
}
