import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/settings/application/notification_settings_controller.dart';
import 'package:urijip_app/features/settings/data/notification_settings_repository.dart';

/// 알림 설정. 종류마다 켜고 끈다.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsControllerProvider);

    Future<void> toggle(NotificationKind kind, bool on) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref
            .read(notificationSettingsControllerProvider.notifier)
            .toggle(kind, on);
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('알림 설정')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () =>
                ref.invalidate(notificationSettingsControllerProvider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (values) => ListView(
          children: [
            for (final kind in NotificationKind.values)
              SwitchListTile(
                title: Text(kind.label),
                subtitle: Text(kind.description),
                value: values[kind] ?? true,
                onChanged: (on) => toggle(kind, on),
              ),
            const ListTile(subtitle: Text('SOS와 문의 답변 알림은 끌 수 없습니다.')),
          ],
        ),
      ),
    );
  }
}
