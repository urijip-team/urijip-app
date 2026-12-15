enum ChatMessageType { text, image, system }

/// 채팅 메시지 (`ChatMessageResponse`). 이전 메시지 조회와 실시간 메시지가 같은 형식이다.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.type,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.createdAt,
    required this.unreadCount,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['messageId'] as int,
    type: switch (json['type']) {
      'IMAGE' => ChatMessageType.image,
      'SYSTEM' => ChatMessageType.system,
      _ => ChatMessageType.text,
    },
    senderId: json['senderId'] as int?,
    senderName: json['senderName'] as String?,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    unreadCount: json['unreadCount'] as int,
  );

  final int id;
  final ChatMessageType type;

  /// 시스템 메시지(가족 참여 등)는 `null`이다.
  final int? senderId;
  final String? senderName;

  /// 글이면 내용, 사진이면 서명 URL이다.
  final String content;
  final DateTime createdAt;

  /// 보낸 사람을 뺀, 아직 읽지 않은 가족 수.
  final int unreadCount;

  ChatMessage withUnreadCount(int value) => ChatMessage(
    id: id,
    type: type,
    senderId: senderId,
    senderName: senderName,
    content: content,
    createdAt: createdAt,
    unreadCount: value,
  );
}

/// 누군가 메시지를 읽었다 (`ChatReadResponse`).
/// [userId]가 [previousLastReadMessageId] 다음부터 [lastReadMessageId]까지 읽었다.
class ChatRead {
  const ChatRead({
    required this.userId,
    required this.previousLastReadMessageId,
    required this.lastReadMessageId,
  });

  factory ChatRead.fromJson(Map<String, dynamic> json) => ChatRead(
    userId: json['userId'] as int,
    previousLastReadMessageId: json['previousLastReadMessageId'] as int?,
    lastReadMessageId: json['lastReadMessageId'] as int,
  );

  final int userId;
  final int? previousLastReadMessageId;
  final int lastReadMessageId;

  /// 이 읽음으로 [message]의 안 읽은 수가 하나 줄어드는지.
  bool covers(ChatMessage message) =>
      message.senderId != userId &&
      message.id > (previousLastReadMessageId ?? 0) &&
      message.id <= lastReadMessageId;
}

/// 이전 메시지 한 묶음 (`CursorResponse`). 최신순이다.
class ChatMessagePage {
  const ChatMessagePage({required this.messages, required this.nextCursor});

  final List<ChatMessage> messages;

  /// 더 오래된 메시지를 부를 때 쓰는 값. 없으면 `null`.
  final int? nextCursor;
}
