import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/photo_picker.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';
import 'package:urijip_app/features/chat/data/chat_repository.dart';
import 'package:urijip_app/features/chat/data/chat_socket.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';
import '../../helpers/fake_photo_picker.dart';

/// subject가 1(엄마)인 Access 토큰.
final _token =
    'h.${base64Url.encode(utf8.encode('{"sub":"1"}')).replaceAll('=', '')}.s';

ChatMessage _message(
  int id,
  String content, {
  int? senderId = 2,
  int unreadCount = 0,
  ChatMessageType type = ChatMessageType.text,
}) => ChatMessage(
  id: id,
  type: type,
  senderId: senderId,
  senderName: senderId == null ? null : (senderId == 1 ? '엄마' : '김아이'),
  content: content,
  createdAt: DateTime(2026, 12, 15, 9, id),
  unreadCount: unreadCount,
);

void main() {
  late _FakeChatRepository repository;
  late _FakeChatSocket socket;
  late FakePhotoPicker picker;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': _token,
      'refreshToken': 'refresh',
    });
    repository = _FakeChatRepository([
      _message(
        1,
        '김아이님이 가족에 참여했습니다.',
        senderId: null,
        type: ChatMessageType.system,
      ),
      _message(2, '엄마 어디야?'),
      _message(3, '마트야', senderId: 1, unreadCount: 1),
    ]);
    socket = _FakeChatSocket();
    picker = FakePhotoPicker();
  });

  Future<void> openChat(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
          chatRepositoryProvider.overrideWithValue(repository),
          chatSocketProvider.overrideWithValue(socket),
          photoPickerProvider.overrideWithValue(picker),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('채팅').last);
    await tester.pumpAndSettle();
    socket.connection.setConnected(true);
    await tester.pumpAndSettle();
  }

  testWidgets('이전 메시지와 안 읽은 수를 보여 주고, 마지막 메시지까지 읽음으로 알린다', (tester) async {
    await openChat(tester);

    expect(find.text('김아이님이 가족에 참여했습니다.'), findsOneWidget);
    expect(find.text('엄마 어디야?'), findsOneWidget);
    expect(find.text('김아이'), findsOneWidget); // 남의 메시지에만 이름
    expect(find.text('1'), findsOneWidget);
    expect(socket.connection.readIds, contains(3));
  });

  testWidgets('새 메시지가 오면 보여 주고 읽음으로 알린다', (tester) async {
    await openChat(tester);

    socket.connection.receive(_message(4, '금방 갈게'));
    await tester.pumpAndSettle();

    expect(find.text('금방 갈게'), findsOneWidget);
    expect(socket.connection.readIds.last, 4);
  });

  testWidgets('가족이 읽으면 안 읽은 수가 줄어든다', (tester) async {
    await openChat(tester);

    socket.connection.read(
      const ChatRead(
        userId: 2,
        previousLastReadMessageId: 2,
        lastReadMessageId: 3,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsNothing);
  });

  testWidgets('글을 보내고, 끊겨 있으면 알려 준다', (tester) async {
    await openChat(tester);

    await tester.enterText(find.byType(TextField), '  알았어 ');
    await tester.tap(find.byTooltip('보내기'));
    await tester.pumpAndSettle();
    expect(socket.connection.sent, ['알았어']);

    socket.connection.setConnected(false);
    await tester.pump();
    expect(find.text('연결 중…'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '또');
    await tester.tap(find.byTooltip('보내기'));
    await tester.pump();

    expect(socket.connection.sent, ['알았어']);
    expect(find.text('연결 중입니다. 잠시 뒤에 다시 보내 주세요.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('끊기면 3초 뒤 놓친 메시지를 채우고 다시 잇는다', (tester) async {
    await openChat(tester);

    socket.connection.setConnected(false);
    await tester.pump();
    repository.messages.add(_message(5, '끊긴 사이에 온 메시지'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(socket.connection.reconnects, 1);
    expect(find.text('끊긴 사이에 온 메시지'), findsOneWidget);
  });

  testWidgets('사진을 보내면 바로 보인다', (tester) async {
    picker.files = const [
      PhotoFile(name: 'a.jpg', bytes: [1]),
    ];
    await openChat(tester);

    await tester.tap(find.byTooltip('사진 보내기'));
    await tester.pumpAndSettle();

    expect(repository.images, ['a.jpg']);
    expect(find.byKey(const ValueKey(100)), findsOneWidget);
  });
}

class _FakeChatRepository implements ChatRepository {
  _FakeChatRepository(this.messages);

  /// 오래된 순.
  final List<ChatMessage> messages;
  final images = <String>[];

  @override
  Future<ChatMessagePage> getMessages(int familyId, {int? cursor}) async =>
      ChatMessagePage(
        messages: messages.reversed
            .where((m) => cursor == null || m.id < cursor)
            .toList(),
        nextCursor: null,
      );

  @override
  Future<ChatMessage> sendImage(int familyId, PhotoFile image) async {
    images.add(image.name);
    return _message(
      100,
      'https://s3/chat.jpg',
      senderId: 1,
      type: ChatMessageType.image,
    );
  }
}

class _FakeChatSocket implements ChatSocket {
  late _FakeChatConnection connection;

  @override
  ChatConnection open(int familyId) => connection = _FakeChatConnection();
}

class _FakeChatConnection implements ChatConnection {
  final _messages = StreamController<ChatMessage>.broadcast(sync: true);
  final _reads = StreamController<ChatRead>.broadcast(sync: true);
  final _connected = StreamController<bool>.broadcast(sync: true);
  final sent = <String>[];
  final readIds = <int>[];
  int reconnects = 0;

  void receive(ChatMessage message) => _messages.add(message);
  void read(ChatRead read) => _reads.add(read);
  void setConnected(bool value) => _connected.add(value);

  @override
  Stream<ChatMessage> get messages => _messages.stream;

  @override
  Stream<ChatRead> get reads => _reads.stream;

  @override
  Stream<bool> get connected => _connected.stream;

  @override
  void reconnect() {
    reconnects++;
    setConnected(true);
  }

  @override
  void send(String content) => sent.add(content);

  @override
  void markRead(int messageId) => readIds.add(messageId);

  @override
  void close() {}
}
