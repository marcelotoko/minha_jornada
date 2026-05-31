/// A pre-computed insight derived from diary entries.
class InsightCalculado {
  const InsightCalculado({
    required this.mediaHumor,
    required this.totalRegistros,
    required this.sequenciaAtual,
    required this.humorPorDia,
    required this.emocoesMaisFrequentes,
    required this.gatilhosMaisFrequentes,
    required this.comparativoSemana,
  });

  /// Average humor score (1.0–5.0).
  final double mediaHumor;

  /// Total number of entries.
  final int totalRegistros;

  /// Current streak of days with at least one entry.
  final int sequenciaAtual;

  /// Map of date -> average humor for the last 7 days.
  final Map<DateTime, double> humorPorDia;

  /// Top emotions with their occurrence count.
  final List<MapEntry<String, int>> emocoesMaisFrequentes;

  /// Top triggers with their occurrence count.
  final List<MapEntry<String, int>> gatilhosMaisFrequentes;

  /// Percentage change in average humor vs prior week (can be negative).
  final double comparativoSemana;
}
