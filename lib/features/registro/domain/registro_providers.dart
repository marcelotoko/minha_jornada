import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/registro_repository_firestore.dart';
import 'registro_repository.dart';

/// Provides the [RegistroRepository] implementation.
final registroRepositoryProvider = Provider<RegistroRepository>(
  (_) => RegistroRepositoryFirestore(),
);

/// Stream of all diary entries, ordered by date descending.
final registrosProvider = StreamProvider(
  (ref) => ref.watch(registroRepositoryProvider).watchAll(),
);
