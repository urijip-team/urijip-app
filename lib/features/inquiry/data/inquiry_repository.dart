import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/core/providers.dart';

final inquiryRepositoryProvider = Provider<InquiryRepository>(
  (ref) => InquiryRepository(ref.watch(apiClientProvider)),
);

/// 문의 (`InquiryResponse`). 답변 전이면 [answer]가 `null`이다.
class Inquiry {
  const Inquiry({
    required this.id,
    required this.title,
    required this.content,
    required this.answer,
    required this.answeredAt,
  });

  factory Inquiry.fromJson(Map<String, dynamic> json) => Inquiry(
    id: json['id'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    answer: json['answer'] as String?,
    answeredAt: switch (json['answeredAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
  );

  final int id;
  final String title;
  final String content;
  final String? answer;
  final DateTime? answeredAt;

  bool get answered => answer != null;
}

/// 1:1 문의 API.
class InquiryRepository {
  InquiryRepository(this._api);

  final ApiClient _api;

  /// `GET /api/inquiries`. 내가 쓴 문의, 최신순
  Future<PageResult<Inquiry>> getMyInquiries({int page = 0}) => _api.get(
    '/api/inquiries',
    query: {'page': page, 'size': 20},
    parse: (data) =>
        PageResult.fromJson(data! as Map<String, dynamic>, Inquiry.fromJson),
  );

  /// `POST /api/inquiries`
  Future<Inquiry> create({required String title, required String content}) =>
      _api.post(
        '/api/inquiries',
        body: {'title': title, 'content': content},
        parse: (data) => Inquiry.fromJson(data! as Map<String, dynamic>),
      );
}
