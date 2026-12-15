import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';

/// 입력칸 하나와 버튼 하나로 된 화면. 서버가 실패로 응답하면 그 메시지를 보여 준다.
class SingleFieldForm extends StatefulWidget {
  const SingleFieldForm({
    super.key,
    required this.title,
    required this.label,
    required this.submitLabel,
    required this.onSubmit,
    this.description,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
  });

  final String title;
  final String? description;
  final String label;
  final String submitLabel;
  final int? maxLength;
  final TextCapitalization textCapitalization;

  /// 앞뒤 공백을 뺀 값으로 부른다.
  final Future<void> Function(String value) onSubmit;

  @override
  State<SingleFieldForm> createState() => _SingleFieldFormState();
}

class _SingleFieldFormState extends State<SingleFieldForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await widget.onSubmit(_controller.text.trim());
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
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.description != null) ...[
                  Text(widget.description!),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _controller,
                  decoration: InputDecoration(labelText: widget.label),
                  maxLength: widget.maxLength,
                  textCapitalization: widget.textCapitalization,
                  autofocus: true,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? '${widget.label}을(를) 입력해 주세요.'
                      : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(widget.submitLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
