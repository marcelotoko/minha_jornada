import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'configuracoes_state.dart';

/// Provides the [ConfiguracoesNotifier] and its [ConfiguracoesState].
final configuracoesNotifierProvider =
    StateNotifierProvider<ConfiguracoesNotifier, ConfiguracoesState>(
  (_) => ConfiguracoesNotifier(),
);

/// Manages app settings state.
class ConfiguracoesNotifier extends StateNotifier<ConfiguracoesState> {
  ConfiguracoesNotifier() : super(const ConfiguracoesState());

  /// Toggles push notifications on/off.
  void toggleNotificacoes() => state = state.copyWith(
        notificacoesAtivadas: !state.notificacoesAtivadas,
      );

  /// Toggles morning reminder on/off.
  void toggleLembretesManha() => state = state.copyWith(
        lembretesManha: !state.lembretesManha,
      );

  /// Toggles afternoon reminder on/off.
  void toggleLembretesTarde() => state = state.copyWith(
        lembretesTarde: !state.lembretesTarde,
      );

  /// Toggles night reminder on/off.
  void toggleLembretesNoite() => state = state.copyWith(
        lembretesNoite: !state.lembretesNoite,
      );

  /// Toggles dark theme on/off.
  void toggleTemaEscuro() => state = state.copyWith(
        temaEscuro: !state.temaEscuro,
      );

  /// Toggles biometric lock on/off.
  void toggleBiometria() => state = state.copyWith(
        usaBiometria: !state.usaBiometria,
      );
}
