import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/auth/data/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

/// 회원가입·로그인·로그아웃 API.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  /// `POST /api/auth/signup`
  Future<void> signup({
    required String email,
    required String password,
    required String name,
  }) => _api.post(
    '/api/auth/signup',
    body: {'email': email, 'password': password, 'name': name},
    parse: (_) {},
  );

  /// `POST /api/auth/login`
  Future<LoginResult> login({
    required String email,
    required String password,
  }) => _api.post(
    '/api/auth/login',
    body: {'email': email, 'password': password},
    parse: (data) => LoginResult.fromJson(data! as Map<String, dynamic>),
  );

  /// `POST /api/auth/logout`. [fcmToken]을 주면 이 기기의 푸시 토큰도 지운다.
  Future<void> logout({required String refreshToken, String? fcmToken}) =>
      _api.post(
        '/api/auth/logout',
        body: {'refreshToken': refreshToken, 'fcmToken': ?fcmToken},
        parse: (_) {},
      );
}
