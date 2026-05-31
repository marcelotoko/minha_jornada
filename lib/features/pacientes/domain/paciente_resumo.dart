/// Summary info for a patient shown in the therapist's dashboard.
class PacienteResumo {
  const PacienteResumo({
    required this.id,
    required this.nome,
    required this.mediaHumor,
    required this.totalRegistros,
    required this.ultimoRegistroEm,
    required this.tarefasPendentes,
    required this.temRelatorioNovo,
    this.temAlertaCritico = false,
  });

  final String id;
  final String nome;

  /// Average humor score (1.0–5.0) in last 30 days.
  final double mediaHumor;
  final int totalRegistros;
  final DateTime? ultimoRegistroEm;
  final int tarefasPendentes;

  /// Whether there is a new unread report from the patient.
  final bool temRelatorioNovo;

  /// Whether there is a critical alert (humor ≤ 2).
  final bool temAlertaCritico;

  String get iniciaisNome {
    final parts = nome.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
