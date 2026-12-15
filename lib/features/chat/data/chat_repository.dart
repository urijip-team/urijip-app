import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/chat/data/chat_models.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);

/// 채팅 REST API. 글 메시지 보내기와 실시간 수신은 [ChatSocket]이 한다.
class ChatRepository {
  ChatRepository(this._api);

  final ApiClient _api;

  static ChatMessage _message(Object? data) =>
      ChatMessage.fromJson(data! as Map<String, dynamic>);

  /// `GET /api/families/{familyId}/messages`. [cursor]보다 오래된 메시지를 최신순으로 30개
  Future<ChatMessagePage> getMessages(int familyId, {int? cursor}) => _api.get(
    '/api/families/$familyId/messages',
    query: {'cursor': ?cursor, 'size': 30},
    parse: (data) {
      final json = data! as Map<String, dynamic>;
      return ChatMessagePage(
        messages: (json['content'] as List)
            .map((item) => _message(item))
            .toList(),
        nextCursor: json['hasNext'] == true ? json['nextCursor'] as int? : null,
      );
    },
  );

  /// `POST /api/families/{familyId}/messages/images` (multipart `image`).
  /// 보낸 메시지는 실시간으로도 온다.
  Future<ChatMessage> sendImage(int familyId, PhotoFile image) => _api.post(
    '/api/families/$familyId/messages/images',
    body: FormData.fromMap({
      'image': MultipartFile.fromBytes(
        image.bytes,
        filename: image.name,
        contentType: DioMediaType('image', image.mimeSubtype),
      ),
    }),
    parse: _message,
  );
}
