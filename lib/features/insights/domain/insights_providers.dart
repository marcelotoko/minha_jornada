import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../registro/domain/registro_providers.dart';
import 'insight_calculado.dart';
import 'insights_calculator.dart';

final _calculatorProvider = Provider((_) => InsightsCalculator());

/// Provides computed [InsightCalculado] from current diary entries.
///
/// Returns `null` while entries are loading.
final insightCalculadoProvider = Provider<InsightCalculado?>((ref) {
  final registros = ref.watch(registrosProvider);
  return registros.whenOrNull(
    data: (list) => ref.read(_calculatorProvider).calculate(list),
  );
});
