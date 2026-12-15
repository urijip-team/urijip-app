import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import 'fake_family_repository.dart';

/// 로그인했고 가족이 있는 상태로 앱을 띄우고, 더보기 탭의 [menu]를 연다.
Future<void> openMoreMenu(
  WidgetTester tester,
  String menu, {
  List<Override> overrides = const [],
  String accessToken = 'access',
}) async {
  FlutterSecureStorage.setMockInitialValues({
    'accessToken': accessToken,
    'refreshToken': 'refresh',
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        ...overrides,
      ],
      child: const UrijipApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('더보기'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(menu));
  await tester.pumpAndSettle();
}
