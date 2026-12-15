import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/router/app_router.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/family/data/family_models.dart';

import '../../helpers/fake_family_repository.dart';

void main() {
  const loggedIn = Authenticated();
  const hasFamily = AsyncData<Family?>(testFamily);
  const noFamily = AsyncData<Family?>(null);

  test('토큰을 확인하는 중이면 splash에 둔다', () {
    expect(appRedirect(const AuthUnknown(), noFamily, '/map'), '/splash');
    expect(appRedirect(const AuthUnknown(), noFamily, '/splash'), isNull);
  });

  test('로그인하지 않았으면 로그인으로 보내고, 회원가입은 그대로 둔다', () {
    expect(appRedirect(const Unauthenticated(), noFamily, '/map'), '/login');
    expect(
      appRedirect(const Unauthenticated(), noFamily, '/login/signup'),
      isNull,
    );
  });

  test('가족을 불러오는 중이거나 실패했으면 splash에 둔다', () {
    expect(
      appRedirect(loggedIn, const AsyncLoading<Family?>(), '/login'),
      '/splash',
    );
    expect(
      appRedirect(
        loggedIn,
        AsyncError<Family?>(Exception('network'), StackTrace.empty),
        '/map',
      ),
      '/splash',
    );
  });

  test('가족이 없으면 가족 설정으로 보내고, 만들기·참여는 그대로 둔다', () {
    expect(appRedirect(loggedIn, noFamily, '/map'), '/family-setup');
    expect(appRedirect(loggedIn, noFamily, '/family-setup/join'), isNull);
  });

  test('가족이 있으면 로그인·설정 화면에서 지도로 보내고, 탭은 그대로 둔다', () {
    expect(appRedirect(loggedIn, hasFamily, '/splash'), '/map');
    expect(appRedirect(loggedIn, hasFamily, '/login'), '/map');
    expect(appRedirect(loggedIn, hasFamily, '/family-setup/create'), '/map');
    expect(appRedirect(loggedIn, hasFamily, '/chat'), isNull);
  });
}
