import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/settings/data/notification_settings_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  test('바꾼 항목 하나만 보낸다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'chat': false,
          'schedule': true,
          'allowance': true,
          'notice': true,
          'place': true,
        }),
      ),
    );
    final repository = NotificationSettingsRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final settings = await repository.update(NotificationKind.chat, false);

    expect(adapter.requests.single.method, 'PATCH');
    expect(adapter.requests.single.data, {'chat': false});
    expect(settings[NotificationKind.chat], isFalse);
    expect(settings[NotificationKind.place], isTrue);
  });
}
