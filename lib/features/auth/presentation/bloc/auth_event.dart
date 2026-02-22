part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired on app start to restore session.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// User submitted login form.
class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// User submitted registration form.
class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String role; // 'caller' | 'host'

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  List<Object?> get props => [name, email, password, role];
}

/// User tapped logout.
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
