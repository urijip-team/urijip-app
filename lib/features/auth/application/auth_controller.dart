import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/auth/data/auth_models.dart';
import 'package:urijip_app/features/auth/data/auth_repository.dart';

/// 로그인 상태.
sealed class AuthState {
  const AuthState();
}

/// 앱을 켜고 저장된 토큰을 확인하는 중.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// 로그인됨. 앱을 다시 켜서 토큰으로 들어온 경우 [user]는 `null`이다.
class Authenticated extends AuthState {
  const Authenticated([this.user]);

  final LoginUser? user;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final subscription = ref
        .watch(sessionExpiredProvider)
        .stream
        .listen((_) => state = const Unauthenticated());
    ref.onDispose(subscription.cancel);

    unawaited(_restore());
    return const AuthUnknown();
  }

  Future<void> _restore() async {
    final refreshToken = await ref
        .read(tokenStorageProvider)
        .readRefreshToken();
    state = refreshToken == null
        ? const Unauthenticated()
        : const Authenticated();
  }

  Future<void> login({required String email, required String password}) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    await ref
        .read(tokenStorageProvider)
        .save(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
        );
    state = Authenticated(result.user);
  }

  /// 가입하고 바로 로그인한다.
  Future<void> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    await ref
        .read(authRepositoryProvider)
        .signup(email: email, password: password, name: name);
    await login(email: email, password: password);
  }

  Future<void> logout() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final refreshToken = await tokenStorage.readRefreshToken();
    try {
      if (refreshToken != null) {
        await ref
            .read(authRepositoryProvider)
            .logout(refreshToken: refreshToken);
      }
    } on ApiException {
      // 서버에서 토큰을 지우지 못해도 이 기기에서는 로그아웃한다.
    }
    await forget();
  }

  /// 서버에 알리지 않고 이 기기의 토큰만 지운다. 탈퇴한 뒤처럼 서버에서 이미 끝난 경우에 쓴다.
  Future<void> forget() async {
    await ref.read(tokenStorageProvider).clear();
    state = const Unauthenticated();
  }
}
