import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';

final notificationSettingsRepositoryProvider =
    Provider<NotificationSettingsRepository>(
      (ref) => NotificationSettingsRepository(ref.watch(apiClientProvider)),
    );

/// 끌 수 있는 알림. SOS와 문의 답변은 끌 수 없다.
enum NotificationKind {
  chat('chat', '채팅', '가족이 보낸 메시지'),
  schedule('schedule', '일정', '내일·오늘 시작하는 일정'),
  allowance('allowance', '용돈', '용돈 요청과 처리 결과'),
  notice('notice', '공지', '우리집 공지사항'),
  place('place', '장소 도착·출발', '가족이 등록한 장소에 오가는 것');

  const NotificationKind(this.key, this.label, this.description);

  /// 서버 필드 이름.
  final String key;
  final String label;
  final String description;
}

/// 알림 설정 (`NotificationSettingResponse`). 켜져 있으면 `true`.
typedef NotificationSettings = Map<NotificationKind, bool>;

/// 알림 설정 API.
class NotificationSettingsRepository {
  NotificationSettingsRepository(this._api);

  final ApiClient _api;

  static NotificationSettings _parse(Object? data) {
    final json = data! as Map<String, dynamic>;
    return {
      for (final kind in NotificationKind.values)
        kind: json[kind.key] as bool? ?? true,
    };
  }

  /// `GET /api/users/me/notification-settings`
  Future<NotificationSettings> get() =>
      _api.get('/api/users/me/notification-settings', parse: _parse);

  /// `PATCH /api/users/me/notification-settings`. 보낸 항목만 바뀐다.
  Future<NotificationSettings> update(NotificationKind kind, bool on) =>
      _api.patch(
        '/api/users/me/notification-settings',
        body: {kind.key: on},
        parse: _parse,
      );
}
