/// Application-level settings state.
class ConfiguracoesState {
  const ConfiguracoesState({
    this.notificacoesAtivadas = true,
    this.lembretesManha = true,
    this.lembretesTarde = false,
    this.lembretesNoite = true,
    this.temaEscuro = false,
    this.usaBiometria = true,
  });

  /// Whether push notifications are enabled.
  final bool notificacoesAtivadas;

  /// Whether morning reminders are enabled.
  final bool lembretesManha;

  /// Whether afternoon reminders are enabled.
  final bool lembretesTarde;

  /// Whether night reminders are enabled.
  final bool lembretesNoite;

  /// Whether dark theme is enabled.
  final bool temaEscuro;

  /// Whether biometric lock is enabled.
  final bool usaBiometria;

  /// Returns a copy of this state with the given fields replaced.
  ConfiguracoesState copyWith({
    bool? notificacoesAtivadas,
    bool? lembretesManha,
    bool? lembretesTarde,
    bool? lembretesNoite,
    bool? temaEscuro,
    bool? usaBiometria,
  }) =>
      ConfiguracoesState(
        notificacoesAtivadas:
            notificacoesAtivadas ?? this.notificacoesAtivadas,
        lembretesManha: lembretesManha ?? this.lembretesManha,
        lembretesTarde: lembretesTarde ?? this.lembretesTarde,
        lembretesNoite: lembretesNoite ?? this.lembretesNoite,
        temaEscuro: temaEscuro ?? this.temaEscuro,
        usaBiometria: usaBiometria ?? this.usaBiometria,
      );
}
