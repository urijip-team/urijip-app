import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepository(ref.watch(apiClientProvider)),
);

/// 일정 API.
class ScheduleRepository {
  ScheduleRepository(this._api);

  final ApiClient _api;

  static Schedule _schedule(Object? data) =>
      Schedule.fromJson(data! as Map<String, dynamic>);

  /// `GET /api/families/{familyId}/schedules?month=2026-12`
  Future<MonthlySchedule> getMonthly(int familyId, DateTime month) => _api.get(
    '/api/families/$familyId/schedules',
    query: {'month': '${month.year}-${month.month.toString().padLeft(2, '0')}'},
    parse: (data) => MonthlySchedule.fromJson(data! as Map<String, dynamic>),
  );

  /// `POST /api/families/{familyId}/schedules`
  Future<Schedule> create(int familyId, ScheduleDraft draft) => _api.post(
    '/api/families/$familyId/schedules',
    body: draft.toJson(),
    parse: _schedule,
  );

  /// `PATCH /api/schedules/{scheduleId}`. 모든 항목을 보낸다
  /// (메모는 빈 문자열, 참여자는 빈 배열이면 지워진다).
  Future<Schedule> update(int scheduleId, ScheduleDraft draft) => _api.patch(
    '/api/schedules/$scheduleId',
    body: draft.toJson(),
    parse: _schedule,
  );

  /// `DELETE /api/schedules/{scheduleId}`
  Future<void> delete(int scheduleId) =>
      _api.delete('/api/schedules/$scheduleId', parse: (_) {});
}
