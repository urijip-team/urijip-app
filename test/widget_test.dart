import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';

void main() {
  testWidgets('저장된 토큰이 없으면 로그인 화면을 띄운다', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: UrijipApp()));
    await tester.pumpAndSettle();

    expect(find.text('로그인'), findsOneWidget);
  });

  testWidgets('저장된 토큰이 있으면 하단 탭 화면을 띄운다', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });

    await tester.pumpWidget(const ProviderScope(child: UrijipApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('채팅'));
    await tester.pumpAndSettle();

    expect(find.text('준비 중입니다.'), findsOneWidget);
  });
}
