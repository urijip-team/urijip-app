import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/inquiry/application/inquiries_controller.dart';

/// 1:1 문의 쓰기. 보내면 목록으로 돌아간다.
class InquiryFormScreen extends ConsumerStatefulWidget {
  const InquiryFormScreen({super.key});

  @override
  ConsumerState<InquiryFormScreen> createState() => _InquiryFormScreenState();
}

class _InquiryFormScreenState extends ConsumerState<InquiryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  static String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? '입력해 주세요.' : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await ref
          .read(inquiriesControllerProvider.notifier)
          .create(title: _title.text.trim(), content: _content.text.trim());
      if (mounted) {
        context.go('/more/inquiries');
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('문의하기')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: '제목'),
                maxLength: 100,
                validator: _required,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _content,
                decoration: const InputDecoration(
                  labelText: '내용',
                  alignLabelWithHint: true,
                ),
                minLines: 6,
                maxLines: 12,
                maxLength: 2000,
                validator: _required,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: const Text('보내기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
