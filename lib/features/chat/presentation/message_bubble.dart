import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';

/// 메시지 한 개. 내 메시지는 오른쪽, 가족의 메시지는 이름과 함께 왼쪽, 시스템 메시지는 가운데.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  static String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (message.type == ChatMessageType.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Text(message.content, style: theme.textTheme.bodySmall),
        ),
      );
    }

    final body = message.type == ChatMessageType.image
        ? ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              message.content,
              width: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                width: 200,
                height: 120,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          )
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: mine ? scheme.primaryContainer : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(message.content),
          );

    final meta = Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (message.unreadCount > 0)
          Text(
            '${message.unreadCount}',
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary),
          ),
        Text(_time(message.createdAt), style: theme.textTheme.labelSmall),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (!mine && message.senderName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                message.senderName!,
                style: theme.textTheme.labelMedium,
              ),
            ),
          Row(
            mainAxisAlignment: mine
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (mine) ...[meta, const SizedBox(width: 4)],
              Flexible(child: body),
              if (!mine) ...[const SizedBox(width: 4), meta],
            ],
          ),
        ],
      ),
    );
  }
}
