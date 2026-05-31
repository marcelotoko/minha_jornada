import '../../registro/domain/registro.dart';
import '../../tarefas/domain/tarefa.dart';
import 'paciente_resumo.dart';

/// Full detail for a patient, including records and tasks.
class PacienteDetalhe {
  const PacienteDetalhe({
    required this.resumo,
    required this.registros,
    required this.tarefas,
    required this.notasPrivadas,
  });

  final PacienteResumo resumo;
  final List<Registro> registros;
  final List<Tarefa> tarefas;

  /// Private therapist notes — never visible to the patient.
  final String notasPrivadas;
}
