import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository_firebase.dart';
import 'auth_repository.dart';
import 'usuario.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (_) => AuthRepositoryFirebase(),
);

final authStateChangesProvider = StreamProvider<Usuario?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

final currentUserProvider = Provider<Usuario?>((ref) {
  return ref.watch(authStateChangesProvider).valueOrNull;
});
