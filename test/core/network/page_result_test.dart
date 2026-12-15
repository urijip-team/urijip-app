import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/page_result.dart';

void main() {
  test('목록과 다음 페이지가 있는지 읽는다', () {
    final page = PageResult.fromJson({
      'content': [
        {'id': 1},
        {'id': 2},
      ],
      'page': 0,
      'size': 2,
      'totalElements': 3,
      'totalPages': 2,
    }, (item) => item['id'] as int);

    expect(page.content, [1, 2]);
    expect(page.hasNext, isTrue);
  });

  test('마지막 페이지면 다음이 없다', () {
    final page = PageResult.fromJson({
      'content': [],
      'page': 0,
      'size': 20,
      'totalElements': 0,
      'totalPages': 0,
    }, (item) => item);

    expect(page.hasNext, isFalse);
  });
}
