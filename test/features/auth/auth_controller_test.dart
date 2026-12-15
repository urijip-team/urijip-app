import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/auth/data/auth_models.dart';
import 'package:urijip_app/features/auth/data/auth_repository.dart';

void main() {
  late _FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = _FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('가입하면 같은 이메일·비밀번호로 바로 로그인한다', () async {
    await container
        .read(authControllerProvider.notifier)
        .signup(email: 'mom@urijip.com', password: 'password1234', name: '엄마');

    expect(repository.calls, [
      'signup mom@urijip.com 엄마',
      'login mom@urijip.com',
    ]);
    final state = container.read(authControllerProvider);
    expect(state, isA<Authenticated>());
    expect((state as Authenticated).user?.hasFamily, isFalse);
    expect(
      await container.read(tokenStorageProvider).readAccessToken(),
      'access',
    );
  });
}

class _FakeAuthRepository implements AuthRepository {
  final calls = <String>[];

  @override
  Future<void> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    calls.add('signup $email $name');
  }

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    calls.add('login $email');
    return const LoginResult(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: LoginUser(id: 1, name: '엄마', hasFamily: false),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
