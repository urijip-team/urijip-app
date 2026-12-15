import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';

void main() {
  late FakeFamilyRepository repository;
  String? copied;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });
    repository = FakeFamilyRepository();
    copied = null;
  });

  Future<void> openFamily(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [familyRepositoryProvider.overrideWithValue(repository)],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('우리 가족'));
    await tester.pumpAndSettle();
  }

  testWidgets('방장을 먼저, 부르는 이름으로 멤버를 보여 준다', (tester) async {
    await openFamily(tester);

    final owner = tester.getTopLeft(find.text('엄마'));
    final member = tester.getTopLeft(find.text('김아이'));
    expect(owner.dy, lessThan(member.dy));
    expect(find.text('방장'), findsOneWidget);
    expect(find.text('김엄마'), findsOneWidget);
  });

  testWidgets('초대 코드를 복사한다', (tester) async {
    await openFamily(tester);

    await tester.tap(find.byTooltip('복사'));
    await tester.pumpAndSettle();

    expect(copied, 'AB12CD');
    expect(find.text('초대 코드를 복사했어요.'), findsOneWidget);
  });

  testWidgets('새 초대 코드를 만들면 바뀐 코드를 보여 준다', (tester) async {
    await openFamily(tester);

    await tester.tap(find.byTooltip('새 코드 만들기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('바꾸기'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['reissue 3']);
    expect(find.text('ZZ9999'), findsOneWidget);
  });

  testWidgets('방장이 아니면 서버의 메시지를 보여 준다', (tester) async {
    repository.error = const ApiException(
      code: 'NOT_FAMILY_OWNER',
      message: '방장 권한이 필요합니다',
      statusCode: 403,
    );
    await openFamily(tester);

    await tester.tap(find.byTooltip('새 코드 만들기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('바꾸기'));
    await tester.pumpAndSettle();

    expect(find.text('방장 권한이 필요합니다'), findsOneWidget);
    expect(find.text('AB12CD'), findsOneWidget);
  });

  testWidgets('내 호칭을 바꾸면 멤버 목록에 바로 보인다', (tester) async {
    await openFamily(tester);

    await tester.tap(find.byTooltip('내 호칭 바꾸기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, ' 막내 ');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['nickname 3 막내']);
    expect(find.text('막내'), findsOneWidget);
  });
}
