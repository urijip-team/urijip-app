import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/settings/data/notification_settings_repository.dart';

final notificationSettingsControllerProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationSettingsController,
      NotificationSettings
    >(NotificationSettingsController.new);

/// 알림 설정. 스위치를 바꾸면 화면에 먼저 반영하고, 서버가 거절하면 되돌린다.
class NotificationSettingsController
    extends AsyncNotifier<NotificationSettings> {
  @override
  Future<NotificationSettings> build() =>
      ref.read(notificationSettingsRepositoryProvider).get();

  Future<void> toggle(NotificationKind kind, bool on) async {
    final before = state.value;
    if (before == null) {
      return;
    }
    state = AsyncData({...before, kind: on});
    try {
      state = AsyncData(
        await ref.read(notificationSettingsRepositoryProvider).update(kind, on),
      );
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}
