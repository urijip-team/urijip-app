import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/settings/data/notification_settings_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  bool switchOf(WidgetTester tester, String label) => tester
      .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, label))
      .value;

  testWidgets('저장된 설정을 스위치로 보여 준다', (tester) async {
    await openMoreMenu(
      tester,
      '알림 설정',
      overrides: [
        notificationSettingsRepositoryProvider.overrideWithValue(
          _FakeRepository({NotificationKind.chat: false}),
        ),
      ],
    );

    expect(switchOf(tester, '채팅'), isFalse);
    expect(switchOf(tester, '일정'), isTrue);
  });

  testWidgets('스위치를 끄면 서버에 보낸다', (tester) async {
    final repository = _FakeRepository({});
    await openMoreMenu(
      tester,
      '알림 설정',
      overrides: [
        notificationSettingsRepositoryProvider.overrideWithValue(repository),
      ],
    );

    await tester.tap(find.widgetWithText(SwitchListTile, '공지'));
    await tester.pumpAndSettle();

    expect(repository.updates, ['notice false']);
    expect(switchOf(tester, '공지'), isFalse);
  });

  testWidgets('서버가 거절하면 되돌리고 메시지를 보여 준다', (tester) async {
    final repository = _FakeRepository({})
      ..error = const ApiException(
        code: 'INTERNAL_SERVER_ERROR',
        message: '서버 오류가 발생했습니다',
        statusCode: 500,
      );
    await openMoreMenu(
      tester,
      '알림 설정',
      overrides: [
        notificationSettingsRepositoryProvider.overrideWithValue(repository),
      ],
    );

    await tester.tap(find.widgetWithText(SwitchListTile, '용돈'));
    await tester.pumpAndSettle();

    expect(switchOf(tester, '용돈'), isTrue);
    expect(find.text('서버 오류가 발생했습니다'), findsOneWidget);
  });
}

class _FakeRepository implements NotificationSettingsRepository {
  _FakeRepository(NotificationSettings off)
    : settings = {
        for (final kind in NotificationKind.values) kind: off[kind] ?? true,
      };

  NotificationSettings settings;
  ApiException? error;
  final updates = <String>[];

  @override
  Future<NotificationSettings> get() async => settings;

  @override
  Future<NotificationSettings> update(NotificationKind kind, bool on) async {
    updates.add('${kind.key} $on');
    if (error != null) {
      throw error!;
    }
    return settings = {...settings, kind: on};
  }
}
