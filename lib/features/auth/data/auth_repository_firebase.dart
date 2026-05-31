import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/tipo_usuario.dart';
import '../domain/usuario.dart';

/// Firebase implementation of [AuthRepository].
final class AuthRepositoryFirebase implements AuthRepository {
  AuthRepositoryFirebase()
      : _auth = FirebaseAuth.instance,
        _db = FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Usuario? _cachedUser;

  @override
  Usuario? get currentUser => _cachedUser;

  @override
  Stream<Usuario?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _cachedUser = null;
        return null;
      }
      final usuario = await _fetchUsuario(firebaseUser.uid);
      _cachedUser = usuario;
      return usuario;
    });
  }

  @override
  Future<(Usuario?, AuthFailure?)> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) return (null, const ServerFailure());

      final usuario = await _fetchUsuario(uid);
      if (usuario == null) return (null, const ServerFailure());

      _cachedUser = usuario;
      return (usuario, null);
    } on FirebaseAuthException catch (e) {
      return (null, _mapAuthException(e));
    } catch (_) {
      return (null, const ServerFailure());
    }
  }

  @override
  Future<(Usuario?, AuthFailure?)> signUp({
    required String nome,
    required String email,
    required String password,
    required TipoUsuario tipo,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) return (null, const ServerFailure());

      final codigoVinculo =
          tipo == TipoUsuario.terapeuta ? _generateCodigo() : null;

      await _db.collection('usuarios').doc(uid).set({
        'uid': uid,
        'nome': nome,
        'email': email,
        'tipo': tipo.name,
        'criadoEm': FieldValue.serverTimestamp(),
        'codigoVinculo': codigoVinculo,
      });

      final usuario = Usuario(
        id: uid,
        nome: nome,
        email: email,
        tipo: tipo,
        codigoVinculo: codigoVinculo,
      );
      _cachedUser = usuario;
      return (usuario, null);
    } on FirebaseAuthException catch (e) {
      return (null, _mapAuthException(e));
    } catch (_) {
      return (null, const ServerFailure());
    }
  }

  @override
  Future<AuthFailure?> vincularTerapeuta({required String codigo}) async {
    final paciente = _cachedUser;
    if (paciente == null) return const ServerFailure();

    try {
      final query = await _db
          .collection('usuarios')
          .where('tipo', isEqualTo: TipoUsuario.terapeuta.name)
          .where('codigoVinculo', isEqualTo: codigo.trim())
          .limit(1)
          .get();

      if (query.docs.isEmpty) return const CodigoVinculoInvalido();

      final terapeutaId = query.docs.first.id;

      await _db.collection('vinculos').add({
        'pacienteId': paciente.id,
        'terapeutaId': terapeutaId,
        'codigoVinculo': codigo.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (_) {
      return const ServerFailure();
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    _cachedUser = null;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<Usuario?> _fetchUsuario(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return Usuario(
      id: uid,
      nome: data['nome'] as String,
      email: data['email'] as String,
      tipo: TipoUsuario.values.byName(data['tipo'] as String),
      codigoVinculo: data['codigoVinculo'] as String?,
    );
  }

  String _generateCodigo() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rng = Random.secure();
    return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  AuthFailure _mapAuthException(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        const InvalidCredentials(),
      'email-already-in-use' => const EmailAlreadyInUse(),
      _ => ServerFailure(e.message ?? 'Ocorreu um erro. Tente novamente.'),
    };
  }
}
