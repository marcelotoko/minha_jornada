import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/registro.dart';
import '../domain/registro_providers.dart';

/// State for the quick-entry form.
class NovoRegistroState {
  const NovoRegistroState({
    this.humor = 3,
    this.texto = '',
    this.emocoesSelecionadas = const [],
    this.gatilhosSelecionados = const [],
    this.isLoading = false,
    this.saved = false,
  });

  final int humor;
  final String texto;
  final List<String> emocoesSelecionadas;
  final List<String> gatilhosSelecionados;
  final bool isLoading;
  final bool saved;

  NovoRegistroState copyWith({
    int? humor,
    String? texto,
    List<String>? emocoesSelecionadas,
    List<String>? gatilhosSelecionados,
    bool? isLoading,
    bool? saved,
  }) =>
      NovoRegistroState(
        humor: humor ?? this.humor,
        texto: texto ?? this.texto,
        emocoesSelecionadas:
            emocoesSelecionadas ?? this.emocoesSelecionadas,
        gatilhosSelecionados:
            gatilhosSelecionados ?? this.gatilhosSelecionados,
        isLoading: isLoading ?? this.isLoading,
        saved: saved ?? this.saved,
      );
}

final novoRegistroNotifierProvider = StateNotifierProvider.autoDispose<
    NovoRegistroNotifier, NovoRegistroState>(
  (ref) => NovoRegistroNotifier(ref),
);

/// ViewModel for the quick-entry screen.
class NovoRegistroNotifier extends StateNotifier<NovoRegistroState> {
  NovoRegistroNotifier(this._ref) : super(const NovoRegistroState());

  final Ref _ref;

  void setHumor(int humor) => state = state.copyWith(humor: humor);

  void setTexto(String texto) => state = state.copyWith(texto: texto);

  void toggleEmocao(String emocao) {
    final list = List<String>.from(state.emocoesSelecionadas);
    if (list.contains(emocao)) {
      list.remove(emocao);
    } else {
      list.add(emocao);
    }
    state = state.copyWith(emocoesSelecionadas: list);
  }

  void toggleGatilho(String gatilho) {
    final list = List<String>.from(state.gatilhosSelecionados);
    if (list.contains(gatilho)) {
      list.remove(gatilho);
    } else {
      list.add(gatilho);
    }
    state = state.copyWith(gatilhosSelecionados: list);
  }

  /// Saves the current entry.
  Future<void> salvar() async {
    state = state.copyWith(isLoading: true);
    final registro = Registro(
      id: const Uuid().v4(),
      humor: state.humor,
      texto: state.texto.trim().isEmpty ? null : state.texto.trim(),
      emocoes: state.emocoesSelecionadas,
      gatilhos: state.gatilhosSelecionados,
      criadoEm: DateTime.now(),
    );
    await _ref.read(registroRepositoryProvider).save(registro);
    state = state.copyWith(isLoading: false, saved: true);
  }
}
