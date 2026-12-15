import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/auth/presentation/login_screen.dart';
import 'package:urijip_app/features/auth/presentation/signup_screen.dart';
import 'package:urijip_app/features/auth/presentation/splash_screen.dart';
import 'package:urijip_app/features/family/presentation/family_create_screen.dart';
import 'package:urijip_app/features/family/presentation/family_join_screen.dart';
import 'package:urijip_app/features/family/presentation/family_setup_screen.dart';
import 'package:urijip_app/features/home/presentation/home_shell.dart';
import 'package:urijip_app/features/home/presentation/more_screen.dart';
import 'package:urijip_app/features/home/presentation/placeholder_screen.dart';

/// 준비 중인 하단 탭 경로. [HomeShell]의 탭 순서와 같고, 마지막 탭은 더보기다.
const _tabs = [
  ('/map', '지도'),
  ('/chat', '채팅'),
  ('/calendar', '캘린더'),
  ('/album', '앨범'),
];

final routerProvider = Provider<GoRouter>((ref) {
  // 로그인 상태가 바뀌면 redirect를 다시 계산한다.
  final authState = ValueNotifier<AuthState>(ref.read(authControllerProvider));
  ref.listen(authControllerProvider, (_, next) => authState.value = next);
  ref.onDispose(authState.dispose);

  final router = GoRouter(
    initialLocation: '/map',
    refreshListenable: authState,
    redirect: (context, state) =>
        _redirect(authState.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'signup',
            builder: (context, state) => const SignupScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/family-setup',
        builder: (context, state) => const FamilySetupScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const FamilyCreateScreen(),
          ),
          GoRoute(
            path: 'join',
            builder: (context, state) => const FamilyJoinScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          for (final (path, title) in _tabs)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: path,
                  builder: (context, state) => PlaceholderScreen(title: title),
                ),
              ],
            ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// 로그인하지 않았으면 로그인 화면으로, 로그인했으면 지도 탭으로 보낸다.
String? _redirect(AuthState auth, String location) {
  return switch (auth) {
    AuthUnknown() => location == '/splash' ? null : '/splash',
    Unauthenticated() => location.startsWith('/login') ? null : '/login',
    Authenticated() =>
      location.startsWith('/login') || location == '/splash' ? '/map' : null,
  };
}
