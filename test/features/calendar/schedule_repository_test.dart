import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  test('달을 2026-03 형식으로 보내고 일정과 생일을 읽는다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'schedules': [
            {
              'id': 1,
              'title': '가족 여행',
              'memo': null,
              'startAt': '2026-03-07T00:00:00+09:00',
              'endAt': '2026-03-08T23:59:00+09:00',
              'allDay': true,
              'participantIds': [1, 2],
              'createdBy': 1,
            },
          ],
          'birthdays': [
            {'userId': 2, 'name': '김아이', 'date': '2026-03-09'},
          ],
        }),
      ),
    );
    final repository = ScheduleRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final month = await repository.getMonthly(3, DateTime(2026, 3));

    expect(adapter.requests.single.path, '/api/families/3/schedules');
    expect(adapter.requests.single.queryParameters, {'month': '2026-03'});
    final trip = month.schedules.single;
    final start = DateTime.utc(2026, 3, 6, 15).toLocal();
    expect(trip.startAt, start);
    expect(month.schedulesOn(start), [trip]);
    expect(month.schedulesOn(start.add(const Duration(days: 3))), isEmpty);
    expect(month.birthdaysOn(DateTime(2026, 3, 9)).single.name, '김아이');
  });

  test('시각을 UTC로 보낸다', () {
    final draft = ScheduleDraft(
      title: '병원',
      memo: '',
      startAt: DateTime.utc(2026, 3, 7, 1),
      endAt: DateTime.utc(2026, 3, 7, 2),
      allDay: false,
      participantIds: const [],
    );

    expect(draft.toJson()['startAt'], '2026-03-07T01:00:00.000Z');
  });
}
