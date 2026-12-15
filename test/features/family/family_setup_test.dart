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

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });
    repository = FakeFamilyRepository(null);
  });

  Future<void> openSetup(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [familyRepositoryProvider.overrideWithValue(repository)],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('가족이 없으면 만들기·참여 화면이 뜬다', (tester) async {
    await openSetup(tester);

    expect(find.text('가족과 함께 시작해요'), findsOneWidget);
  });

  testWidgets('가족을 만들면 하단 탭으로 간다', (tester) async {
    await openSetup(tester);

    await tester.tap(find.text('가족 만들기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), ' 우리 가족 ');
    await tester.tap(find.text('만들기'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['create 우리 가족']);
    expect(find.text('지도'), findsWidgets);
  });

  testWidgets('없는 초대 코드면 서버의 메시지를 보여 주고 그대로 있다', (tester) async {
    repository.error = const ApiException(
      code: 'INVITE_CODE_NOT_FOUND',
      message: '존재하지 않는 초대 코드입니다',
      statusCode: 404,
    );
    await openSetup(tester);

    await tester.tap(find.text('초대 코드로 참여하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'WRONG1');
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['join WRONG1']);
    expect(find.text('존재하지 않는 초대 코드입니다'), findsOneWidget);
  });
}
