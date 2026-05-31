/// Severity level of an alert.
enum AlertaNivel { critico, atencao, informativo }

/// Represents a therapist notification about a patient.
class Alerta {
  const Alerta({
    required this.id,
    required this.pacienteId,
    required this.pacienteNome,
    required this.nivel,
    required this.mensagem,
    required this.criadoEm,
    this.lido = false,
  });

  final String id;
  final String pacienteId;
  final String pacienteNome;
  final AlertaNivel nivel;
  final String mensagem;
  final DateTime criadoEm;
  final bool lido;

  Alerta copyWith({bool? lido}) => Alerta(
        id: id,
        pacienteId: pacienteId,
        pacienteNome: pacienteNome,
        nivel: nivel,
        mensagem: mensagem,
        criadoEm: criadoEm,
        lido: lido ?? this.lido,
      );
}
