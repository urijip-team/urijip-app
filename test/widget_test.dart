import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/features/auth/data/auth_repository.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import 'helpers/fake_family_repository.dart';

void main() {
  testWidgets('저장된 토큰이 없으면 로그인 화면을 띄운다', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('로그인'), findsOneWidget);
  });

  testWidgets('저장된 토큰이 있으면 하단 탭 화면을 띄운다', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('채팅'));
    await tester.pumpAndSettle();

    expect(find.text('준비 중입니다.'), findsOneWidget);
  });

  testWidgets('더보기에서 로그아웃하면 로그인 화면으로 돌아간다', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });
    final authRepository = _FakeAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('로그아웃'));
    await tester.pumpAndSettle();

    expect(find.text('로그인'), findsOneWidget);
    expect(authRepository.loggedOutWith, 'refresh');
  });
}

class _FakeAuthRepository implements AuthRepository {
  String? loggedOutWith;

  @override
  Future<void> logout({required String refreshToken, String? fcmToken}) async {
    loggedOutWith = refreshToken;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
