import 'registro.dart';

/// Contract for diary entry persistence.
abstract interface class RegistroRepository {
  /// Returns all entries ordered by date descending.
  Stream<List<Registro>> watchAll();

  /// Returns entries from a date range.
  Stream<List<Registro>> watchByPeriod(DateTime from, DateTime to);

  /// Saves a new entry and returns it with a generated id.
  Future<Registro> save(Registro registro);

  /// Deletes an entry by id.
  Future<void> delete(String id);
}
