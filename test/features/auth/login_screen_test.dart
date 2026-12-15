import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/auth/data/auth_models.dart';
import 'package:urijip_app/features/auth/data/auth_repository.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> login(WidgetTester tester, AuthRepository repository) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('이메일'), 'mom@urijip.com');
    await tester.enterText(find.bySemanticsLabel('비밀번호'), 'password1234');
    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
  }

  testWidgets('로그인하면 하단 탭 화면으로 간다', (tester) async {
    await login(tester, _FakeAuthRepository());

    expect(find.text('지도'), findsWidgets);
    expect(find.text('로그인'), findsNothing);
  });

  testWidgets('로그인에 실패하면 서버의 메시지를 보여 준다', (tester) async {
    await login(
      tester,
      _FakeAuthRepository(
        error: const ApiException(
          code: 'LOGIN_FAILED',
          message: '이메일 또는 비밀번호가 올바르지 않습니다',
          statusCode: 401,
        ),
      ),
    );

    expect(find.text('이메일 또는 비밀번호가 올바르지 않습니다'), findsOneWidget);
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.error});

  final ApiException? error;

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    if (error != null) {
      throw error!;
    }
    return const LoginResult(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: LoginUser(id: 1, name: '엄마', hasFamily: true),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
