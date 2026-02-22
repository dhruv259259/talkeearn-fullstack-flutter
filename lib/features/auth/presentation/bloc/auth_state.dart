part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// App just launched — session check not yet started.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Async operation in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Valid session — user object available for routing.
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

/// No valid session — route to login.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Auth operation failed (login/register error).
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
