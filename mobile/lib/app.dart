import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/profile/profile_bloc.dart';
import 'blocs/tasks/task_bloc.dart';
import 'core/api_client.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/token_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/task_repository.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  late final TokenStorage _tokens = TokenStorage();
  late final ApiClient _api = ApiClient(_tokens);
  late final AuthRepository _authRepo = AuthRepository(_api, _tokens);
  late final TaskRepository _taskRepo = TaskRepository(_api);
  late final AuthBloc _authBloc = AuthBloc(_authRepo)..add(const AuthStarted());
  late final GoRouter _router = createRouter(_authBloc);

  @override
  void initState() {
    super.initState();
    // Expired or revoked token -> sign out, the router then shows the login screen
    _api.onUnauthorized = () => _authBloc.add(const AuthLogoutRequested());
  }

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  void _showMessage(String? message, {required bool isError}) {
    if (message == null) return;
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red.shade700 : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider(create: (_) => TaskBloc(_taskRepo)),
        BlocProvider(create: (_) => ProfileBloc(_authRepo)),
      ],
      child: MaterialApp.router(
        title: 'GetFly To-Do',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: _router,
        scaffoldMessengerKey: _messengerKey,
        builder: (context, child) => MultiBlocListener(
          listeners: [
            // Drop the previous user's tasks as soon as anyone signs out
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (p, c) =>
                  p.status != c.status && c.status == AuthStatus.unauthenticated,
              listener: (context, _) => context.read<TaskBloc>().add(const TasksCleared()),
            ),
            // Feedback for task actions (create, update, complete, delete)
            BlocListener<TaskBloc, TaskState>(
              listenWhen: (p, c) =>
                  p.actionStatus != c.actionStatus &&
                  (c.actionStatus == ActionStatus.success ||
                      c.actionStatus == ActionStatus.failure),
              listener: (context, state) => _showMessage(
                state.actionMessage,
                isError: state.actionStatus == ActionStatus.failure,
              ),
            ),
            // Feedback for profile actions; share the updated user with the auth state
            BlocListener<ProfileBloc, ProfileState>(
              listenWhen: (p, c) =>
                  p.status != c.status &&
                  (c.status == ProfileStatus.success || c.status == ProfileStatus.failure),
              listener: (context, state) {
                _showMessage(state.message, isError: state.status == ProfileStatus.failure);
                if (state.status == ProfileStatus.success && state.user != null) {
                  context.read<AuthBloc>().add(AuthUserChanged(state.user!));
                }
              },
            ),
          ],
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
