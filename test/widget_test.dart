import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';

void main() {
  testWidgets('앱이 뜬다', (tester) async {
    await tester.pumpWidget(const UrijipApp());

    expect(find.text('우리집'), findsOneWidget);
  });
}
