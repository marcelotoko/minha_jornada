import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/paciente_repository_firestore.dart';
import 'paciente_detalhe.dart';
import 'paciente_repository.dart';
import 'paciente_resumo.dart';

final pacienteRepositoryProvider = Provider<PacienteRepository>(
  (_) => PacienteRepositoryFirestore(),
);

final pacientesProvider = StreamProvider<List<PacienteResumo>>(
  (ref) => ref.watch(pacienteRepositoryProvider).watchAll(),
);

final pacienteDetalheProvider =
    FutureProvider.family<PacienteDetalhe?, String>(
  (ref, id) => ref.watch(pacienteRepositoryProvider).fetchDetalhe(id),
);
