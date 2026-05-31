import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_providers.dart';
import '../domain/auth_repository.dart';
import '../domain/tipo_usuario.dart';
import 'auth_state.dart';

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

/// Manages authentication state and operations.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  /// Signs in with [email] and [password].
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    final (user, failure) = await _repository.signIn(
      email: email,
      password: password,
    );
    if (failure != null) {
      state = AuthError(failure);
    } else {
      state = AuthAuthenticated(user!);
    }
  }

  /// Creates a new account.
  Future<void> signUp({
    required String nome,
    required String email,
    required String password,
    required TipoUsuario tipo,
  }) async {
    state = const AuthLoading();
    final (user, failure) = await _repository.signUp(
      nome: nome,
      email: email,
      password: password,
      tipo: tipo,
    );
    if (failure != null) {
      state = AuthError(failure);
    } else {
      state = AuthAuthenticated(user!);
    }
  }

  /// Links to a therapist via [codigo].
  Future<AuthFailure?> vincularTerapeuta({required String codigo}) {
    return _repository.vincularTerapeuta(codigo: codigo);
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    await _repository.signOut();
    state = const AuthUnauthenticated();
  }

  /// Clears error state back to unauthenticated.
  void clearError() {
    if (state is AuthError) {
      state = const AuthUnauthenticated();
    }
  }
}
