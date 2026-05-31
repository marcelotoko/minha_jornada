import 'alerta.dart';

/// Contract for alert persistence and retrieval.
abstract interface class AlertaRepository {
  /// Returns all alerts ordered by date descending.
  Stream<List<Alerta>> watchAll();

  /// Marks an alert as read.
  Future<void> marcarLido(String id);

  /// Marks all alerts as read.
  Future<void> marcarTodosLidos();
}
