part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.submitting = false,
    this.error,
  });

  final AuthStatus status;
  final AppUser? user;
  final bool submitting;
  final String? error;

  @override
  List<Object?> get props => [status, user, submitting, error];
}
