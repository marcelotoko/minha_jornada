import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../registro/domain/registro.dart';
import '../../registro/domain/registro_providers.dart';
import '../domain/relatorio_providers.dart';

/// State for the report builder screen.
class RelatorioState {
  const RelatorioState({
    this.registros = const [],
    this.selecionados = const [],
    this.isLoading = false,
    this.sent = false,
    this.error,
  });

  final List<Registro> registros;
  final List<String> selecionados;
  final bool isLoading;
  final bool sent;
  final String? error;

  RelatorioState copyWith({
    List<Registro>? registros,
    List<String>? selecionados,
    bool? isLoading,
    bool? sent,
    String? error,
  }) =>
      RelatorioState(
        registros: registros ?? this.registros,
        selecionados: selecionados ?? this.selecionados,
        isLoading: isLoading ?? this.isLoading,
        sent: sent ?? this.sent,
        error: error ?? this.error,
      );
}

final relatorioNotifierProvider = StateNotifierProvider.autoDispose<
    RelatorioNotifier, RelatorioState>(
  (ref) => RelatorioNotifier(ref),
);

/// ViewModel for building and sending a report.
class RelatorioNotifier extends StateNotifier<RelatorioState> {
  RelatorioNotifier(this._ref) : super(const RelatorioState()) {
    _loadRegistros();
  }

  final Ref _ref;

  void _loadRegistros() {
    _ref.listen(registrosProvider, (_, next) {
      next.whenData(
        (list) => state = state.copyWith(registros: list),
      );
    });
  }

  void toggle(String registroId) {
    final list = List<String>.from(state.selecionados);
    if (list.contains(registroId)) {
      list.remove(registroId);
    } else {
      list.add(registroId);
    }
    state = state.copyWith(selecionados: list);
  }

  void selectAll() {
    state = state.copyWith(
      selecionados: state.registros.map((r) => r.id).toList(),
    );
  }

  void clearSelection() {
    state = state.copyWith(selecionados: []);
  }

  /// Sends the selected records as a report.
  Future<void> enviar() async {
    if (state.selecionados.isEmpty) return;
    state = state.copyWith(isLoading: true);
    try {
      final datas = state.registros
          .where((r) => state.selecionados.contains(r.id))
          .map((r) => r.criadoEm)
          .toList()
        ..sort();
      await _ref.read(relatorioRepositoryProvider).enviar(
            registroIds: state.selecionados,
            periodoInicio: datas.first,
            periodoFim: datas.last,
          );
      state = state.copyWith(isLoading: false, sent: true);
    } on Exception catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}
