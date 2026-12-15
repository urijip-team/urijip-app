import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';
import 'package:urijip_app/features/chat/data/chat_repository.dart';
import 'package:urijip_app/features/chat/data/chat_socket.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';

/// 채팅방 상태.
class ChatState {
  const ChatState({
    required this.messages,
    required this.nextCursor,
    required this.connected,
    this.loadingOlder = false,
  });

  /// 오래된 것부터 최신 순.
  final List<ChatMessage> messages;

  /// 더 오래된 메시지가 있으면 그 커서.
  final int? nextCursor;

  /// 실시간 연결 여부. 끊겨 있으면 글을 보낼 수 없다.
  final bool connected;
  final bool loadingOlder;

  ChatState copyWith({
    List<ChatMessage>? messages,
    int? Function()? nextCursor,
    bool? connected,
    bool? loadingOlder,
  }) => ChatState(
    messages: messages ?? this.messages,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    connected: connected ?? this.connected,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

final chatControllerProvider =
    AsyncNotifierProvider.autoDispose<ChatController, ChatState>(
      ChatController.new,
    );

/// 가족 채팅방. 화면에 있는 동안 실시간으로 연결하고, 받은 메시지를 읽음으로 알린다.
///
/// 연결이 끊기면 [reconnectDelay] 뒤에 최근 메시지를 REST로 다시 불러와(이때 토큰도 갱신된다)
/// 놓친 메시지를 채우고 다시 잇는다.
class ChatController extends AsyncNotifier<ChatState> {
  static const reconnectDelay = Duration(seconds: 3);

  late int _familyId;
  ChatConnection? _connection;
  Timer? _reconnectTimer;

  @override
  Future<ChatState> build() async {
    final family = await ref.watch(familyControllerProvider.future);
    if (family == null) {
      return const ChatState(messages: [], nextCursor: null, connected: false);
    }
    _familyId = family.id;

    final connection = ref.read(chatSocketProvider).open(_familyId);
    _connection = connection;
    final subscriptions = [
      connection.messages.listen(_onMessage),
      connection.reads.listen(_onRead),
      connection.connected.listen(_onConnected),
    ];
    ref.onDispose(() {
      for (final s in subscriptions) {
        s.cancel();
      }
      _reconnectTimer?.cancel();
      connection.close();
    });

    final page = await ref.read(chatRepositoryProvider).getMessages(_familyId);
    final messages = page.messages.reversed.toList();
    _markReadUpTo(messages);
    return ChatState(
      messages: messages,
      nextCursor: page.nextCursor,
      connected: false,
    );
  }

  /// 새 메시지를 합친다. 이미 있는 메시지(같은 id)는 새 값으로 바꾼다.
  static List<ChatMessage> _merge(
    List<ChatMessage> current,
    Iterable<ChatMessage> incoming,
  ) {
    final byId = {for (final m in current) m.id: m};
    for (final m in incoming) {
      byId[m.id] = m;
    }
    return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  }

  void _markReadUpTo(List<ChatMessage> messages) {
    if (messages.isNotEmpty) {
      _connection?.markRead(messages.last.id);
    }
  }

  void _onMessage(ChatMessage message) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(messages: _merge(current.messages, [message])),
    );
    _connection?.markRead(message.id);
  }

  void _onRead(ChatRead read) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        messages: [
          for (final m in current.messages)
            read.covers(m) && m.unreadCount > 0
                ? m.withUnreadCount(m.unreadCount - 1)
                : m,
        ],
      ),
    );
  }

  void _onConnected(bool connected) {
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(connected: connected));
    }
    if (connected) {
      // 연결 전에 받은 메시지까지 읽음으로 알린다.
      _markReadUpTo(current?.messages ?? const []);
      return;
    }
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(reconnectDelay, _catchUpAndReconnect);
  }

  Future<void> _catchUpAndReconnect() async {
    try {
      final page = await ref
          .read(chatRepositoryProvider)
          .getMessages(_familyId);
      final current = state.value;
      if (current != null) {
        state = AsyncData(
          current.copyWith(messages: _merge(current.messages, page.messages)),
        );
      }
    } catch (_) {
      // 서버에 닿지 않아도 다시 이어 본다. 실패하면 다시 끊김이 온다.
    }
    _connection?.reconnect();
  }

  /// 글을 보낸다. 연결이 끊겨 있으면 `false`.
  bool send(String content) {
    if (!(state.value?.connected ?? false)) {
      return false;
    }
    _connection?.send(content);
    return true;
  }

  /// 사진을 보낸다. 보낸 메시지는 실시간으로도 오지만 끊겨 있을 수 있어 바로 합친다.
  Future<void> sendImage(PhotoFile image) async {
    final message = await ref
        .read(chatRepositoryProvider)
        .sendImage(_familyId, image);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(messages: _merge(current.messages, [message])),
      );
    }
  }

  /// 더 오래된 메시지를 앞에 붙인다.
  Future<void> loadOlder() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null || cursor == null || current.loadingOlder) {
      return;
    }
    state = AsyncData(current.copyWith(loadingOlder: true));
    try {
      final page = await ref
          .read(chatRepositoryProvider)
          .getMessages(_familyId, cursor: cursor);
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          messages: _merge(latest.messages, page.messages),
          nextCursor: () => page.nextCursor,
          loadingOlder: false,
        ),
      );
    } catch (_) {
      state = AsyncData((state.value ?? current).copyWith(loadingOlder: false));
      rethrow;
    }
  }
}
