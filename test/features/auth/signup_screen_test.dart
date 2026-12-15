import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/auth/data/auth_models.dart';
import 'package:urijip_app/features/auth/data/auth_repository.dart';
import 'package:urijip_app/features/auth/presentation/signup_screen.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> openSignup(WidgetTester tester, AuthRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('처음이세요? 회원가입'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String email = 'mom@urijip.com',
    String password = 'password1234',
    String confirm = 'password1234',
  }) async {
    await tester.enterText(_field('이메일'), email);
    await tester.enterText(_field('이름'), '엄마');
    await tester.enterText(_field('비밀번호'), password);
    await tester.enterText(_field('비밀번호 확인'), confirm);
    await tester.tap(find.text('가입하기'));
    await tester.pumpAndSettle();
  }

  testWidgets('입력이 잘못되면 서버에 보내지 않고 알려 준다', (tester) async {
    final repo = _FakeAuthRepository();
    await openSignup(tester, repo);

    await fill(tester, email: 'mom', password: 'short', confirm: 'different');

    expect(find.text('이메일 형식이 올바르지 않습니다.'), findsOneWidget);
    expect(find.text('8자 이상 입력해 주세요.'), findsOneWidget);
    expect(find.text('비밀번호가 같지 않습니다.'), findsOneWidget);
    expect(repo.signedUp, isFalse);
  });

  testWidgets('이미 가입된 이메일이면 서버의 메시지를 보여 준다', (tester) async {
    await openSignup(
      tester,
      _FakeAuthRepository(
        error: const ApiException(
          code: 'EMAIL_DUPLICATED',
          message: '이미 가입된 이메일입니다',
          statusCode: 409,
        ),
      ),
    );

    await fill(tester);

    expect(find.text('이미 가입된 이메일입니다'), findsOneWidget);
  });

  testWidgets('가입하면 가족 만들기·참여 화면으로 간다', (tester) async {
    final repo = _FakeAuthRepository();
    await openSignup(tester, repo);

    await fill(tester);

    expect(repo.signedUp, isTrue);
    // 갓 가입해 가족이 없으므로 가족 만들기·참여로 간다.
    expect(find.text('가족과 함께 시작해요'), findsOneWidget);
  });
}

/// 회원가입 화면 안의 입력칸. 아래에 깔린 로그인 화면의 같은 이름 칸은 뺀다.
Finder _field(String label) => find.descendant(
  of: find.byType(SignupScreen),
  matching: find.widgetWithText(TextFormField, label),
);

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.error});

  final ApiException? error;
  bool signedUp = false;

  @override
  Future<void> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    if (error != null) {
      throw error!;
    }
    signedUp = true;
  }

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async => const LoginResult(
    accessToken: 'access',
    refreshToken: 'refresh',
    user: LoginUser(id: 1, name: '엄마', hasFamily: false),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
