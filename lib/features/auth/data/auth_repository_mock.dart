import 'dart:async';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/tipo_usuario.dart';
import '../domain/usuario.dart';

/// Mock implementation of [AuthRepository] for development.
///
/// Accepts any credentials and simulates async operations.
final class AuthRepositoryMock implements AuthRepository {
  final _controller = StreamController<Usuario?>.broadcast();
  Usuario? _currentUser;

  @override
  Usuario? get currentUser => _currentUser;

  @override
  Stream<Usuario?> get authStateChanges => _controller.stream;

  @override
  Future<(Usuario?, AuthFailure?)> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (password.length < 6) {
      return (null, const InvalidCredentials());
    }
    final user = Usuario(
      id: 'mock-id-001',
      nome: email.split('@').first,
      email: email,
      tipo: TipoUsuario.paciente,
    );
    _currentUser = user;
    _controller.add(user);
    return (user, null);
  }

  @override
  Future<(Usuario?, AuthFailure?)> signUp({
    required String nome,
    required String email,
    required String password,
    required TipoUsuario tipo,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (password.length < 6) {
      return (
        null,
        const ServerFailure('Senha deve ter ao menos 6 caracteres.'),
      );
    }
    final user = Usuario(
      id: 'mock-id-002',
      nome: nome,
      email: email,
      tipo: tipo,
      codigoVinculo:
          tipo == TipoUsuario.terapeuta ? 'MOCK-CODE-123' : null,
    );
    _currentUser = user;
    _controller.add(user);
    return (user, null);
  }

  @override
  Future<AuthFailure?> vincularTerapeuta({required String codigo}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (codigo.trim().isEmpty) {
      return const CodigoVinculoInvalido();
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}
