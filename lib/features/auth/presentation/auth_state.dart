import '../domain/auth_failure.dart';
import '../domain/usuario.dart';

/// Represents the state of the authentication flow.
sealed class AuthState {
  const AuthState();
}

/// Initial / loading state.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Currently loading an auth operation.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Successfully authenticated.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.usuario);
  final Usuario usuario;
}

/// Not authenticated.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// An auth operation failed.
final class AuthError extends AuthState {
  const AuthError(this.failure);
  final AuthFailure failure;
}
