import '../../registro/domain/registro.dart';
import 'insight_calculado.dart';

/// Computes insights from a list of [Registro] entries.
final class InsightsCalculator {
  /// Returns computed insights for the last 30 days.
  InsightCalculado calculate(List<Registro> registros) {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final recent = registros
        .where((r) => r.criadoEm.isAfter(thirtyDaysAgo))
        .toList();

    final mediaHumor = recent.isEmpty
        ? 0.0
        : recent.map((r) => r.humor).reduce((a, b) => a + b) /
            recent.length;

    final humorPorDia = _computeHumorPorDia(registros);
    final emocoes = _countFrequency(
      recent.expand((r) => r.emocoes),
    );
    final gatilhos = _countFrequency(
      recent.expand((r) => r.gatilhos),
    );
    final sequencia = _computeStreak(registros, now);
    final comparativo = _comparativoSemana(registros, now);

    return InsightCalculado(
      mediaHumor: mediaHumor,
      totalRegistros: recent.length,
      sequenciaAtual: sequencia,
      humorPorDia: humorPorDia,
      emocoesMaisFrequentes: emocoes,
      gatilhosMaisFrequentes: gatilhos,
      comparativoSemana: comparativo,
    );
  }

  Map<DateTime, double> _computeHumorPorDia(
    List<Registro> registros,
  ) {
    final now = DateTime.now();
    final result = <DateTime, double>{};
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(
        now.year,
        now.month,
        now.day - i,
      );
      final dayRegistros = registros.where((r) {
        final d = r.criadoEm;
        return d.year == day.year &&
            d.month == day.month &&
            d.day == day.day;
      }).toList();
      if (dayRegistros.isNotEmpty) {
        result[day] =
            dayRegistros.map((r) => r.humor).reduce((a, b) => a + b) /
                dayRegistros.length;
      }
    }
    return result;
  }

  List<MapEntry<String, int>> _countFrequency(
    Iterable<String> items,
  ) {
    final map = <String, int>{};
    for (final item in items) {
      map[item] = (map[item] ?? 0) + 1;
    }
    return (map.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(5)
        .toList();
  }

  int _computeStreak(List<Registro> registros, DateTime now) {
    var streak = 0;
    var day = DateTime(now.year, now.month, now.day);
    while (true) {
      final hasEntry = registros.any((r) {
        final d = r.criadoEm;
        return d.year == day.year &&
            d.month == day.month &&
            d.day == day.day;
      });
      if (!hasEntry) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double _comparativoSemana(
    List<Registro> registros,
    DateTime now,
  ) {
    final thisWeekStart = now.subtract(const Duration(days: 7));
    final lastWeekStart = now.subtract(const Duration(days: 14));

    final thisWeek = registros
        .where((r) => r.criadoEm.isAfter(thisWeekStart))
        .toList();
    final lastWeek = registros
        .where(
          (r) =>
              r.criadoEm.isAfter(lastWeekStart) &&
              r.criadoEm.isBefore(thisWeekStart),
        )
        .toList();

    if (lastWeek.isEmpty || thisWeek.isEmpty) return 0.0;

    final thisAvg =
        thisWeek.map((r) => r.humor).reduce((a, b) => a + b) /
            thisWeek.length;
    final lastAvg =
        lastWeek.map((r) => r.humor).reduce((a, b) => a + b) /
            lastWeek.length;

    return ((thisAvg - lastAvg) / lastAvg) * 100;
  }
}
