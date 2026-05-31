import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tarefa_repository_firestore.dart';
import 'tarefa_repository.dart';

final tarefaRepositoryProvider = Provider<TarefaRepository>(
  (_) => TarefaRepositoryFirestore(),
);

final tarefasProvider = StreamProvider(
  (ref) => ref.watch(tarefaRepositoryProvider).watchAll(),
);
