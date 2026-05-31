/// Represents a report sent to the therapist.
class Relatorio {
  const Relatorio({
    required this.id,
    required this.registroIds,
    required this.periodoInicio,
    required this.periodoFim,
    required this.enviadoEm,
    this.resumo,
  });

  final String id;
  final List<String> registroIds;
  final DateTime periodoInicio;
  final DateTime periodoFim;
  final DateTime enviadoEm;
  final String? resumo;
}
