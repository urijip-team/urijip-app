import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/inquiry/data/inquiry_repository.dart';

import '../../helpers/fake_adapter.dart';

void main() {
  test('답변 전후의 문의를 읽는다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'content': [
            {
              'id': 2,
              'title': '위치가 안 보여요',
              'content': '내용',
              'answer': null,
              'answeredAt': null,
            },
            {
              'id': 1,
              'title': '가족 이름 변경',
              'content': '내용',
              'answer': '설정에서 바꿀 수 있습니다.',
              'answeredAt': '2026-12-14T10:00:00+09:00',
            },
          ],
          'page': 0,
          'size': 20,
          'totalElements': 2,
          'totalPages': 1,
        }),
      ),
    );
    final repository = InquiryRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final page = await repository.getMyInquiries();

    expect(adapter.requests.single.queryParameters, {'page': 0, 'size': 20});
    expect(page.content.map((i) => i.answered), [false, true]);
    expect(page.content.last.answeredAt, DateTime.utc(2026, 12, 14, 1));
  });
}
