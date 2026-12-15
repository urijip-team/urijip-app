import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:urijip_app/features/auth/presentation/login_screen.dart';
import 'package:urijip_app/features/home/presentation/home_shell.dart';
import 'package:urijip_app/features/home/presentation/placeholder_screen.dart';

/// 하단 탭 경로. [HomeShell]의 탭 순서와 같다.
const _tabs = [
  ('/map', '지도'),
  ('/chat', '채팅'),
  ('/calendar', '캘린더'),
  ('/album', '앨범'),
  ('/more', '더보기'),
];

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/map',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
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
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
