import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/features/inquiry/data/inquiry_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  late _FakeInquiryRepository repository;

  setUp(() => repository = _FakeInquiryRepository());

  Future<void> openInquiries(WidgetTester tester) => openMoreMenu(
    tester,
    '1:1 문의',
    overrides: [inquiryRepositoryProvider.overrideWithValue(repository)],
  );

  testWidgets('답변 여부를 보여 주고, 누르면 답변을 펼친다', (tester) async {
    await openInquiries(tester);

    expect(find.text('답변 완료'), findsOneWidget);
    expect(find.text('답변 대기'), findsOneWidget);

    await tester.tap(find.text('가족 이름 변경'));
    await tester.pumpAndSettle();

    expect(find.text('설정에서 바꿀 수 있습니다.'), findsOneWidget);
  });

  testWidgets('문의를 쓰면 목록 맨 위에 보인다', (tester) async {
    await openInquiries(tester);

    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '제목'), ' 알림 ');
    await tester.enterText(
      find.widgetWithText(TextFormField, '내용'),
      '알림이 안 와요',
    );
    await tester.tap(find.text('보내기'));
    await tester.pumpAndSettle();

    expect(repository.created, [('알림', '알림이 안 와요')]);
    final titles = tester
        .widgetList<ExpansionTile>(find.byType(ExpansionTile))
        .map((tile) => (tile.title as Text).data);
    expect(titles.first, '알림');
  });

  testWidgets('제목이나 내용이 비면 보내지 않는다', (tester) async {
    await openInquiries(tester);

    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('보내기'));
    await tester.pumpAndSettle();

    expect(find.text('입력해 주세요.'), findsNWidgets(2));
    expect(repository.created, isEmpty);
  });
}

class _FakeInquiryRepository implements InquiryRepository {
  final created = <(String, String)>[];

  @override
  Future<PageResult<Inquiry>> getMyInquiries({int page = 0}) async =>
      PageResult(
        content: [
          const Inquiry(
            id: 2,
            title: '위치가 안 보여요',
            content: '지도에 가족이 안 보여요',
            answer: null,
            answeredAt: null,
          ),
          Inquiry(
            id: 1,
            title: '가족 이름 변경',
            content: '어떻게 바꾸나요',
            answer: '설정에서 바꿀 수 있습니다.',
            answeredAt: DateTime(2026, 12, 14),
          ),
        ],
        page: 0,
        totalPages: 1,
        totalElements: 2,
      );

  @override
  Future<Inquiry> create({
    required String title,
    required String content,
  }) async {
    created.add((title, content));
    return Inquiry(
      id: 3,
      title: title,
      content: content,
      answer: null,
      answeredAt: null,
    );
  }
}
