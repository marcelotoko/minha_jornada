import 'tarefa.dart';

/// Contract for therapeutic tasks persistence.
abstract interface class TarefaRepository {
  /// Returns all tasks ordered by date.
  Stream<List<Tarefa>> watchAll();

  /// Saves a response to a task.
  Future<void> responder({
    required String tarefaId,
    required String resposta,
  });

  /// Toggles a checklist item.
  Future<void> toggleItem({
    required String tarefaId,
    required String item,
  });
}
