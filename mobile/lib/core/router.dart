import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../data/models/task.dart';
import '../presentation/screens/change_password_screen.dart';
import '../presentation/screens/home_shell.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/profile_screen.dart';
import '../presentation/screens/register_screen.dart';
import '../presentation/screens/splash_screen.dart';
import '../presentation/screens/task_form_screen.dart';
import '../presentation/screens/tasks_screen.dart';

/// Re-runs the router's redirect whenever the auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

const _authRoutes = ['/login', '/register'];

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final location = state.matchedLocation;

      // Still checking for a saved session
      if (status == AuthStatus.unknown) return location == '/splash' ? null : '/splash';

      // Signed out: only the login and register screens are reachable
      if (status == AuthStatus.unauthenticated) {
        return _authRoutes.contains(location) ? null : '/login';
      }

      // Signed in: skip the splash and auth screens
      if (location == '/splash' || _authRoutes.contains(location)) return '/tasks';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/tasks', builder: (_, __) => const TasksScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(path: '/tasks/new', builder: (_, __) => const TaskFormScreen()),
      GoRoute(
        path: '/tasks/:id/edit',
        builder: (_, state) => TaskFormScreen(task: state.extra as Task?),
      ),
      GoRoute(path: '/profile/password', builder: (_, __) => const ChangePasswordScreen()),
    ],
  );
}
