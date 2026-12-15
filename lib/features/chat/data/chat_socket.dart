import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:urijip_app/core/config/env.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/core/storage/token_storage.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';

final chatSocketProvider = Provider<ChatSocket>(
  (ref) => StompChatSocket(ref.watch(tokenStorageProvider)),
);

/// 서버 주소(`http(s)://…`)를 WebSocket 주소(`ws(s)://…/ws`)로 바꾼다.
String webSocketUrl(String apiBaseUrl) {
  final uri = Uri.parse(apiBaseUrl);
  return uri
      .replace(
        scheme: uri.scheme == 'https' ? 'wss' : 'ws',
        path: '${uri.path.replaceAll(RegExp(r'/$'), '')}/ws',
      )
      .toString();
}

/// 가족 채팅방 실시간 연결을 연다. 테스트에서는 가짜로 바꾼다.
abstract interface class ChatSocket {
  ChatConnection open(int familyId);
}

/// 한 가족의 채팅 실시간 연결.
///
/// 끊겨도 스스로 다시 잇지 않는다. 다시 이을 때 Access 토큰을 새로 읽어야 해서,
/// [connected]가 `false`가 되면 쓰는 쪽이 토큰을 갱신하고 [reconnect]를 부른다.
abstract interface class ChatConnection {
  Stream<ChatMessage> get messages;
  Stream<ChatRead> get reads;

  /// 연결되면 `true`, 끊기면 `false`.
  Stream<bool> get connected;

  void reconnect();

  /// `/pub/chat`
  void send(String content);

  /// `/pub/chat/read`. [messageId]까지 읽었다.
  void markRead(int messageId);

  void close();
}

/// STOMP(`/ws`)로 잇는다. CONNECT 프레임의 `Authorization` 헤더로 인증한다.
class StompChatSocket implements ChatSocket {
  StompChatSocket(this._tokens, {String? url})
    : _url = url ?? webSocketUrl(Env.apiBaseUrl);

  final TokenStorage _tokens;
  final String _url;

  @override
  ChatConnection open(int familyId) =>
      _StompChatConnection(familyId, _url, _tokens)..reconnect();
}

class _StompChatConnection implements ChatConnection {
  _StompChatConnection(this._familyId, this._url, this._tokens);

  final int _familyId;
  final String _url;
  final TokenStorage _tokens;
  final _messages = StreamController<ChatMessage>.broadcast();
  final _reads = StreamController<ChatRead>.broadcast();
  final _connected = StreamController<bool>.broadcast();
  StompClient? _client;
  bool _closed = false;

  @override
  Stream<ChatMessage> get messages => _messages.stream;

  @override
  Stream<ChatRead> get reads => _reads.stream;

  @override
  Stream<bool> get connected => _connected.stream;

  @override
  Future<void> reconnect() async {
    _client?.deactivate();
    final token = await _tokens.readAccessToken();
    if (_closed) {
      return;
    }
    void disconnected([_]) {
      if (!_closed) {
        _connected.add(false);
      }
    }

    _client = StompClient(
      config: StompConfig(
        url: _url,
        stompConnectHeaders: {'Authorization': 'Bearer $token'},
        // 서버의 하트비트(10초)에 맞춘다.
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        // 다시 잇기는 쓰는 쪽이 한다(새 토큰이 필요하다).
        reconnectDelay: Duration.zero,
        onConnect: _onConnect,
        onStompError: disconnected,
        onWebSocketError: disconnected,
        onWebSocketDone: disconnected,
      ),
    )..activate();
  }

  void _onConnect(StompFrame _) {
    final base = '/sub/family/$_familyId';
    _client!
      ..subscribe(
        destination: '$base/chat',
        callback: (frame) => _messages.add(
          ChatMessage.fromJson(jsonDecode(frame.body!) as Map<String, dynamic>),
        ),
      )
      ..subscribe(
        destination: '$base/read',
        callback: (frame) => _reads.add(
          ChatRead.fromJson(jsonDecode(frame.body!) as Map<String, dynamic>),
        ),
      );
    _connected.add(true);
  }

  void _publish(String destination, Map<String, Object> body) {
    if (_client?.connected ?? false) {
      _client!.send(destination: destination, body: jsonEncode(body));
    }
  }

  @override
  void send(String content) =>
      _publish('/pub/chat', {'familyId': _familyId, 'content': content});

  @override
  void markRead(int messageId) => _publish('/pub/chat/read', {
    'familyId': _familyId,
    'messageId': messageId,
  });

  @override
  void close() {
    _closed = true;
    _client?.deactivate();
    _messages.close();
    _reads.close();
    _connected.close();
  }
}
