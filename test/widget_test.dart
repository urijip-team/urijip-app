import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';

void main() {
  testWidgets('하단 탭으로 화면을 옮긴다', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UrijipApp()));
    await tester.pumpAndSettle();

    expect(find.text('지도'), findsWidgets);

    await tester.tap(find.text('채팅'));
    await tester.pumpAndSettle();

    expect(find.text('채팅'), findsWidgets);
    expect(find.text('준비 중입니다.'), findsOneWidget);
  });
}
