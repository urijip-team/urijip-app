import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/album/data/album_models.dart' show Photo;
import 'package:urijip_app/features/album/presentation/album_screen.dart';
import 'package:urijip_app/features/album/presentation/albums_screen.dart';
import 'package:urijip_app/features/album/presentation/photo_screen.dart';
import 'package:urijip_app/features/auth/application/auth_controller.dart';
import 'package:urijip_app/features/auth/presentation/login_screen.dart';
import 'package:urijip_app/features/auth/presentation/signup_screen.dart';
import 'package:urijip_app/features/auth/presentation/splash_screen.dart';
import 'package:urijip_app/features/calendar/data/schedule_models.dart';
import 'package:urijip_app/features/calendar/presentation/calendar_screen.dart';
import 'package:urijip_app/features/calendar/presentation/schedule_form_screen.dart';
import 'package:urijip_app/features/calendar/presentation/todos_screen.dart';
import 'package:urijip_app/features/chat/presentation/chat_screen.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/data/family_models.dart';
import 'package:urijip_app/features/family/presentation/family_create_screen.dart';
import 'package:urijip_app/features/family/presentation/family_join_screen.dart';
import 'package:urijip_app/features/family/presentation/family_screen.dart';
import 'package:urijip_app/features/family/presentation/family_setup_screen.dart';
import 'package:urijip_app/features/home/presentation/home_shell.dart';
import 'package:urijip_app/features/home/presentation/more_screen.dart';
import 'package:urijip_app/features/home/presentation/placeholder_screen.dart';
import 'package:urijip_app/features/inquiry/presentation/inquiries_screen.dart';
import 'package:urijip_app/features/inquiry/presentation/inquiry_form_screen.dart';
import 'package:urijip_app/features/notice/presentation/notices_screen.dart';
import 'package:urijip_app/features/profile/presentation/profile_screen.dart';
import 'package:urijip_app/features/settings/presentation/notification_settings_screen.dart';

/// 하단 탭(경로, 제목). [HomeShell]의 탭 순서와 같고, 마지막 탭은 더보기다.
const _tabs = [
  ('/map', '지도'),
  ('/chat', '채팅'),
  ('/calendar', '캘린더'),
  ('/album', '앨범'),
];

/// 만든 탭의 화면. 여기에 없는 탭은 [PlaceholderScreen]이다.
final _tabRoutes = <String, GoRoute>{
  '/chat': GoRoute(
    path: '/chat',
    builder: (context, state) => const ChatScreen(),
  ),
  '/album': GoRoute(
    path: '/album',
    builder: (context, state) => const AlbumsScreen(),
    routes: [
      GoRoute(
        path: ':albumId',
        builder: (context, state) =>
            AlbumScreen(albumId: int.parse(state.pathParameters['albumId']!)),
        routes: [
          // 사진은 격자에서 extra로 받는다. 없으면 앨범으로 돌아간다.
          GoRoute(
            path: 'photos/:photoId',
            redirect: (context, state) => state.extra is Photo
                ? null
                : '/album/${state.pathParameters['albumId']}',
            builder: (context, state) => PhotoScreen(
              albumId: int.parse(state.pathParameters['albumId']!),
              photo: state.extra! as Photo,
            ),
          ),
        ],
      ),
    ],
  ),
  '/calendar': GoRoute(
    path: '/calendar',
    builder: (context, state) => const CalendarScreen(),
    routes: [
      GoRoute(path: 'todos', builder: (context, state) => const TodosScreen()),
      // 새 일정은 ?date=2026-12-15, 고칠 일정은 extra로 받는다.
      GoRoute(
        path: 'schedule',
        builder: (context, state) {
          final schedule = state.extra as Schedule?;
          final date = DateTime.tryParse(
            state.uri.queryParameters['date'] ?? '',
          );
          return ScheduleFormScreen(
            day: schedule?.startAt ?? date ?? DateTime.now(),
            schedule: schedule,
          );
        },
      ),
    ],
  ),
};

final routerProvider = Provider<GoRouter>((ref) {
  // 로그인 상태나 내 가족이 바뀌면 redirect를 다시 계산한다.
  final session = ValueNotifier<(AuthState, AsyncValue<Family?>)>((
    ref.read(authControllerProvider),
    ref.read(familyControllerProvider),
  ));
  ref.listen(
    authControllerProvider,
    (_, auth) => session.value = (auth, session.value.$2),
  );
  ref.listen(
    familyControllerProvider,
    (_, family) => session.value = (session.value.$1, family),
  );
  ref.onDispose(session.dispose);

  final router = GoRouter(
    initialLocation: '/map',
    refreshListenable: session,
    redirect: (context, state) =>
        appRedirect(session.value.$1, session.value.$2, state.matchedLocation),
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
                _tabRoutes[path] ??
                    GoRoute(
                      path: path,
                      builder: (context, state) =>
                          PlaceholderScreen(title: title),
                    ),
              ],
            ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (context, state) => const ProfileScreen(),
                  ),
                  GoRoute(
                    path: 'family',
                    builder: (context, state) => const FamilyScreen(),
                  ),
                  GoRoute(
                    path: 'notices',
                    builder: (context, state) => const NoticesScreen(),
                  ),
                  GoRoute(
                    path: 'notification-settings',
                    builder: (context, state) =>
                        const NotificationSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'inquiries',
                    builder: (context, state) => const InquiriesScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const InquiryFormScreen(),
                      ),
                    ],
                  ),
                ],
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

/// 로그인과 가족 여부에 따라 갈 곳을 정한다. 그대로 두면 `null`.
///
/// - 토큰을 확인하거나 가족을 불러오는 중이면 `/splash`
/// - 로그인하지 않았으면 `/login`(회원가입 포함)
/// - 가족이 없으면 `/family-setup`(만들기·참여 포함)
/// - 가족이 있으면 하단 탭. 로그인·가족 설정 화면에 있었다면 `/map`
String? appRedirect(
  AuthState auth,
  AsyncValue<Family?> family,
  String location,
) {
  String? stayUnder(String prefix) =>
      location.startsWith(prefix) ? null : prefix;

  switch (auth) {
    case AuthUnknown():
      return stayUnder('/splash');
    case Unauthenticated():
      return stayUnder('/login');
    case Authenticated():
      break;
  }
  // 불러오다 실패한 경우도 splash에서 다시 시도한다.
  if (family.isLoading || family.hasError) {
    return stayUnder('/splash');
  }
  if (family.value == null) {
    return stayUnder('/family-setup');
  }
  const entryPrefixes = ['/splash', '/login', '/family-setup'];
  return entryPrefixes.any(location.startsWith) ? '/map' : null;
}
