import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';
import 'package:urijip_app/features/notice/data/notice_repository.dart';

import '../../helpers/fake_family_repository.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });
  });

  Future<void> openNotices(
    WidgetTester tester,
    _FakeNoticeRepository repo,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
          noticeRepositoryProvider.overrideWithValue(repo),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('공지사항'));
    await tester.pumpAndSettle();
  }

  testWidgets('제목을 누르면 내용을 펼친다', (tester) async {
    await openNotices(tester, _FakeNoticeRepository(totalPages: 1));

    expect(find.text('공지 1'), findsOneWidget);
    expect(find.text('내용 1'), findsNothing);

    await tester.tap(find.text('공지 1'));
    await tester.pumpAndSettle();

    expect(find.text('내용 1'), findsOneWidget);
  });

  testWidgets('더 보기를 누르면 다음 페이지를 이어 붙인다', (tester) async {
    final repo = _FakeNoticeRepository(totalPages: 2);
    await openNotices(tester, repo);

    await tester.tap(find.text('더 보기'));
    await tester.pumpAndSettle();

    expect(repo.requestedPages, [0, 1]);
    expect(find.text('공지 1'), findsOneWidget);
    expect(find.text('공지 21'), findsOneWidget);
    expect(find.text('더 보기'), findsNothing);
  });

  test('날짜를 2026.12.15 형식으로 보여 준다', () {
    expect(formatDate(DateTime(2026, 12, 5)), '2026.12.05');
  });
}

class _FakeNoticeRepository implements NoticeRepository {
  _FakeNoticeRepository({required this.totalPages});

  final int totalPages;
  final requestedPages = <int>[];

  @override
  Future<PageResult<Notice>> getNotices({int page = 0}) async {
    requestedPages.add(page);
    final first = page * 20 + 1;
    return PageResult(
      content: [
        Notice(
          id: first,
          title: '공지 $first',
          content: '내용 $first',
          createdAt: DateTime(2026, 12, 15),
        ),
      ],
      page: page,
      totalPages: totalPages,
      totalElements: totalPages,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
