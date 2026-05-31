import 'relatorio.dart';

/// Contract for report operations.
abstract interface class RelatorioRepository {
  /// Returns all sent reports.
  Future<List<Relatorio>> fetchAll();

  /// Sends a report with the selected [registroIds].
  Future<Relatorio> enviar({
    required List<String> registroIds,
    required DateTime periodoInicio,
    required DateTime periodoFim,
  });
}
