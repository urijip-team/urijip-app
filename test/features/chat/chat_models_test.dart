import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';
import 'package:urijip_app/features/chat/data/chat_repository.dart';

import '../../helpers/fake_adapter.dart';

ChatMessage message(int id, {int? senderId = 1}) => ChatMessage(
  id: id,
  type: ChatMessageType.text,
  senderId: senderId,
  senderName: '엄마',
  content: '안녕',
  createdAt: DateTime(2026, 12, 15),
  unreadCount: 1,
);

void main() {
  test('읽음은 구간 안에서 읽은 사람이 보내지 않은 메시지에만 적용된다', () {
    const read = ChatRead(
      userId: 2,
      previousLastReadMessageId: 10,
      lastReadMessageId: 12,
    );

    expect(read.covers(message(10)), isFalse);
    expect(read.covers(message(11)), isTrue);
    expect(read.covers(message(12, senderId: 2)), isFalse);
    expect(read.covers(message(13)), isFalse);
  });

  test('이전 메시지를 커서로 불러오고, 시스템 메시지는 보낸 사람이 없다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'content': [
            {
              'messageId': 7,
              'type': 'SYSTEM',
              'senderId': null,
              'senderName': null,
              'content': '김아이님이 가족에 참여했습니다.',
              'createdAt': '2026-12-15T10:00:00+09:00',
              'unreadCount': 0,
            },
          ],
          'nextCursor': 7,
          'hasNext': true,
        }),
      ),
    );
    final repository = ChatRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final page = await repository.getMessages(3, cursor: 20);

    expect(adapter.requests.single.queryParameters, {'cursor': 20, 'size': 30});
    expect(page.messages.single.type, ChatMessageType.system);
    expect(page.messages.single.senderId, isNull);
    expect(page.nextCursor, 7);
  });
}
