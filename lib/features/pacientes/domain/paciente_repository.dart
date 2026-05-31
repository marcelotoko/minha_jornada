import 'paciente_detalhe.dart';
import 'paciente_resumo.dart';

/// Contract for therapist-side patient data access.
abstract interface class PacienteRepository {
  /// Returns all linked patients.
  Stream<List<PacienteResumo>> watchAll();

  /// Returns full detail for a patient by [id].
  Future<PacienteDetalhe?> fetchDetalhe(String id);

  /// Saves private therapist notes for a patient.
  Future<void> salvarNotas({
    required String pacienteId,
    required String notas,
  });

  /// Sends a new task to the patient.
  Future<void> enviarTarefa({
    required String pacienteId,
    required String titulo,
    required String descricao,
  });
}
