import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/profile/application/my_profile_controller.dart';
import 'package:urijip_app/features/profile/data/profile_repository.dart';
import 'package:urijip_app/features/profile/presentation/withdraw_tile.dart';

/// 내 프로필 수정: 이름, 생일, 상태 메시지.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myProfileControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('내 프로필')),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(myProfileControllerProvider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (value) => value == null
            ? const Center(child: Text('프로필을 찾을 수 없습니다.'))
            : _ProfileForm(profile: value),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _status = TextEditingController(
    text: widget.profile.statusMessage ?? '',
  );
  late DateTime? _birthday = widget.profile.birthday;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _status.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _birthday = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final before = widget.profile;
    final name = _name.text.trim();
    final status = _status.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(myProfileControllerProvider.notifier)
          .save(
            name: name == before.name ? null : name,
            birthday: _birthday == before.birthday ? null : _birthday,
            statusMessage: status == (before.statusMessage ?? '')
                ? null
                : status,
          );
      messenger.showSnackBar(const SnackBar(content: Text('저장했어요.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final birthday = _birthday;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: '이름'),
            maxLength: 50,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? '이름을 입력해 주세요.' : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _status,
            decoration: const InputDecoration(labelText: '상태 메시지'),
            maxLength: 100,
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('생일'),
            subtitle: Text(birthday == null ? '정하지 않음' : formatDate(birthday)),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickBirthday,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('저장'),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const WithdrawTile(),
        ],
      ),
    );
  }
}
