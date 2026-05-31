import 'auth_failure.dart';
import 'tipo_usuario.dart';
import 'usuario.dart';

/// Contract for authentication operations.
abstract interface class AuthRepository {
  /// Returns the currently authenticated user, or null if not authenticated.
  Usuario? get currentUser;

  /// Stream of auth state changes.
  Stream<Usuario?> get authStateChanges;

  /// Signs in with [email] and [password].
  Future<(Usuario?, AuthFailure?)> signIn({
    required String email,
    required String password,
  });

  /// Creates a new account.
  Future<(Usuario?, AuthFailure?)> signUp({
    required String nome,
    required String email,
    required String password,
    required TipoUsuario tipo,
  });

  /// Links a patient to a therapist using a [codigo].
  Future<AuthFailure?> vincularTerapeuta({required String codigo});

  /// Signs out the current user.
  Future<void> signOut();
}
