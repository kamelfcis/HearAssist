import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/lectures/presentation/screens/course_detail_screen.dart';
import '../../features/lectures/presentation/screens/courses_list_screen.dart';
import '../../features/lectures/presentation/screens/home_screen.dart';
import '../../features/lectures/presentation/screens/library_screen.dart';
import '../../features/lectures/presentation/screens/lecture_details_screen.dart';
import '../../features/lectures/presentation/screens/main_shell_screen.dart';
import '../../features/lectures/presentation/screens/record_lecture_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/settings/presentation/screens/settings_about_screen.dart';
import '../../features/settings/presentation/screens/settings_account_screen.dart';
import '../../features/settings/presentation/screens/settings_appearance_screen.dart';
import '../../features/settings/presentation/screens/settings_data_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/widgets/splash_screen.dart';
import 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellHomeNavKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final _shellCoursesNavKey = GlobalKey<NavigatorState>(debugLabel: 'shellCourses');
final _shellLibraryNavKey = GlobalKey<NavigatorState>(debugLabel: 'shellLibrary');

/// Notifies [GoRouter] when auth changes without recreating the router (which
/// would reset [GoRouter.initialLocation] and break login / deep links).
class _AuthRouterRefresh extends ChangeNotifier {
  void notifyAuthChanged() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRouterRefresh();
  ref.listen(authStateProvider, (previous, next) {
    refresh.notifyAuthChanged();
  });

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellHomeNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellCoursesNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.courses,
                builder: (context, state) => const CoursesListScreen(),
                routes: [
                  GoRoute(
                    path: ':courseId',
                    builder: (_, state) => CourseDetailScreen(
                      courseId: state.pathParameters['courseId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellLibraryNavKey,
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.recordLecture,
        builder: (context, state) {
          final extra = state.extra;
          RecordLectureArgs? args;
          if (extra is RecordLectureArgs) {
            args = extra;
          }
          return RecordLectureScreen(
            courseId: args?.courseId,
            lectureId: args?.lectureId,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '${AppRoutes.lectureDetails}/:id',
        builder: (_, state) =>
            LectureDetailsScreen(lectureId: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'appearance',
            builder: (context, state) => const SettingsAppearanceScreen(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'data',
            builder: (context, state) => const SettingsDataScreen(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'account',
            builder: (context, state) => const SettingsAccountScreen(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'about',
            builder: (context, state) => const SettingsAboutScreen(),
          ),
        ],
      ),
    ],
    redirect: (_, state) {
      final user = ref.read(authRepositoryProvider).currentUser;
      final location = state.uri.path;
      final isAuthLocation = location == AppRoutes.login ||
          location == AppRoutes.forgotPassword;
      final isOnboardingLocation = location == AppRoutes.onboarding;
      final isSplashLocation = location == AppRoutes.splash;

      if (isSplashLocation) {
        return null;
      }

      if (user == null && !isAuthLocation && !isOnboardingLocation) {
        return AppRoutes.login;
      }

      if (user != null && isAuthLocation) {
        return AppRoutes.home;
      }

      return null;
    },
  );

  ref.onDispose(() {
    refresh.dispose();
    router.dispose();
  });

  return router;
});
