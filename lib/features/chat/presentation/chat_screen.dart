import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/album/data/photo_picker.dart';
import 'package:urijip_app/features/chat/application/chat_controller.dart';
import 'package:urijip_app/features/chat/presentation/message_bubble.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/profile/application/my_profile_controller.dart';

/// 채팅 탭: 가족 채팅방.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  bool _sendingImage = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final content = _input.text.trim();
    if (content.isEmpty) {
      return;
    }
    if (ref.read(chatControllerProvider.notifier).send(content)) {
      _input.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('연결 중입니다. 잠시 뒤에 다시 보내 주세요.')),
      );
    }
  }

  Future<void> _sendImage() async {
    final messenger = ScaffoldMessenger.of(context);
    final image = await ref.read(photoPickerProvider).pickOne();
    if (image == null) {
      return;
    }
    setState(() => _sendingImage = true);
    try {
      await ref.read(chatControllerProvider.notifier).sendImage(image);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) {
        setState(() => _sendingImage = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatControllerProvider);
    final myId = ref.watch(myUserIdProvider).value;
    final familyName = ref.watch(familyControllerProvider).value?.name;
    final connected = chat.value?.connected ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(familyName ?? '채팅'),
        bottom: chat.hasValue && !connected
            ? const PreferredSize(
                preferredSize: Size.fromHeight(24),
                child: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text('연결 중…'),
                ),
              )
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(chatControllerProvider),
                  child: const Text('불러오지 못했습니다. 다시 시도'),
                ),
              ),
              data: (state) => state.messages.isEmpty
                  ? const Center(child: Text('가족에게 첫 메시지를 보내 보세요.'))
                  : NotificationListener<ScrollEndNotification>(
                      // 맨 위(가장 오래된 메시지)까지 올리면 더 불러온다.
                      onNotification: (notification) {
                        if (notification.metrics.extentAfter < 200) {
                          ref.read(chatControllerProvider.notifier).loadOlder();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final message =
                              state.messages[state.messages.length - 1 - index];
                          return MessageBubble(
                            key: ValueKey(message.id),
                            message: message,
                            mine: message.senderId == myId,
                          );
                        },
                      ),
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: '사진 보내기',
                    icon: _sendingImage
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_outlined),
                    onPressed: _sendingImage || !chat.hasValue
                        ? null
                        : _sendImage,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        hintText: '메시지 보내기',
                        counterText: '',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    tooltip: '보내기',
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
