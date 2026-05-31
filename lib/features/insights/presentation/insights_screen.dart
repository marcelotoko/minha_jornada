import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/insights_providers.dart';

/// Self-knowledge screen showing charts and patterns from diary entries.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insight = ref.watch(insightCalculadoProvider);

    if (insight == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Insights'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryRow(insight: insight),
          const SizedBox(height: 20),
          _HumorChart(humorPorDia: insight.humorPorDia),
          const SizedBox(height: 20),
          if (insight.emocoesMaisFrequentes.isNotEmpty) ...[
            _FrequencySection(
              title: 'Emoções mais frequentes',
              icon: Icons.favorite_outline,
              items: insight.emocoesMaisFrequentes,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
          ],
          if (insight.gatilhosMaisFrequentes.isNotEmpty)
            _FrequencySection(
              title: 'Gatilhos mais frequentes',
              icon: Icons.bolt_outlined,
              items: insight.gatilhosMaisFrequentes,
              color: Theme.of(context).colorScheme.error,
            ),
          const SizedBox(height: 20),
          _ComparativoCard(comparativo: insight.comparativoSemana),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.insight});

  final dynamic insight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            emoji: _emojiForMedia(insight.mediaHumor as double),
            label: 'Humor médio',
            value: (insight.mediaHumor as double).toStringAsFixed(1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            emoji: '📝',
            label: 'Registros',
            value: '${insight.totalRegistros}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            emoji: '🔥',
            label: 'Sequência',
            value: '${insight.sequenciaAtual}d',
          ),
        ),
      ],
    );
  }

  String _emojiForMedia(double media) {
    if (media >= 4.5) return '😁';
    if (media >= 3.5) return '🙂';
    if (media >= 2.5) return '😐';
    if (media >= 1.5) return '😟';
    return '😢';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.emoji,
    required this.label,
    required this.value,
  });

  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HumorChart extends StatelessWidget {
  const _HumorChart({required this.humorPorDia});

  final Map<DateTime, double> humorPorDia;

  @override
  Widget build(BuildContext context) {
    if (humorPorDia.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = humorPorDia.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final spots = sortedEntries.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    final dayLabels = sortedEntries
        .map((e) => DateFormat('E', 'pt_BR').format(e.key))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Humor — últimos 7 dias',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  minY: 1,
                  maxY: 5,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 ||
                              index >= dayLabels.length) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            dayLabels[index],
                            style: const TextStyle(fontSize: 11),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withAlpha(30),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrequencySection extends StatelessWidget {
  const _FrequencySection({
    required this.title,
    required this.icon,
    required this.items,
    required this.color,
  });

  final String title;
  final IconData icon;
  final List<MapEntry<String, int>> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxCount = items.isEmpty ? 1 : items.first.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: entry.value / maxCount,
                          backgroundColor: color.withAlpha(30),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(color),
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.value}x',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparativoCard extends StatelessWidget {
  const _ComparativoCard({required this.comparativo});

  final double comparativo;

  @override
  Widget build(BuildContext context) {
    final isPositive = comparativo >= 0;
    final color = isPositive
        ? const Color(0xFF26A69A)
        : Theme.of(context).colorScheme.error;
    final icon = isPositive
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;
    final text = comparativo == 0
        ? 'Humor estável em relação à semana passada'
        : '${isPositive ? '+' : ''}'
            '${comparativo.toStringAsFixed(0)}% '
            'em relação à semana passada';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comparativo semanal',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

