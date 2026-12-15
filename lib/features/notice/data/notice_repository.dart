import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/core/providers.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>(
  (ref) => NoticeRepository(ref.watch(apiClientProvider)),
);

/// 공지 (`NoticeResponse`).
class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory Notice.fromJson(Map<String, dynamic> json) => Notice(
    id: json['id'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
}

/// 공지 API.
class NoticeRepository {
  NoticeRepository(this._api);

  final ApiClient _api;

  /// `GET /api/notices`. 최신순
  Future<PageResult<Notice>> getNotices({int page = 0}) => _api.get(
    '/api/notices',
    query: {'page': page, 'size': 20},
    parse: (data) =>
        PageResult.fromJson(data! as Map<String, dynamic>, Notice.fromJson),
  );
}
