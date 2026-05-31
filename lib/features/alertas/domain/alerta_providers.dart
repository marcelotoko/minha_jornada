import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/alerta_repository_firestore.dart';
import 'alerta.dart';
import 'alerta_repository.dart';

/// Provides the [AlertaRepository] instance.
final alertaRepositoryProvider = Provider<AlertaRepository>(
  (_) => AlertaRepositoryFirestore(),
);

/// Stream of all alerts, updated reactively.
final alertasProvider = StreamProvider<List<Alerta>>(
  (ref) => ref.watch(alertaRepositoryProvider).watchAll(),
);

/// Number of unread alerts.
final alertasNaoLidosProvider = Provider<int>((ref) {
  return ref.watch(alertasProvider).whenOrNull(
            data: (list) => list.where((a) => !a.lido).length,
          ) ??
      0;
});
