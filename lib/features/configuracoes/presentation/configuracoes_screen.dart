import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/domain/auth_providers.dart';
import '../../auth/domain/tipo_usuario.dart';
import '../../auth/domain/usuario.dart';
import '../../auth/presentation/auth_notifier.dart';
import '../../auth/presentation/auth_state.dart';
import '../domain/configuracoes_notifier.dart';
import '../domain/configuracoes_state.dart';

/// App settings screen — shared between patient and therapist apps.
class ConfiguracoesScreen extends ConsumerWidget {
  const ConfiguracoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final usuario = authState is AuthAuthenticated
        ? authState.usuario
        : ref.watch(currentUserProvider);

    final settings = ref.watch(configuracoesNotifierProvider);
    final notifier = ref.read(configuracoesNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // ── Perfil ──────────────────────────────────────────
          if (usuario != null) _PerfilSection(usuario: usuario),
          const Divider(height: 1),

          // ── Notificações (paciente) ─────────────────────────
          if (usuario?.tipo == TipoUsuario.paciente) ...[
            _NotificacoesSection(
              settings: settings,
              notifier: notifier,
            ),
            const Divider(height: 1),
          ],

          // ── Vínculo (terapeuta) ─────────────────────────────
          if (usuario?.tipo == TipoUsuario.terapeuta &&
              usuario?.codigoVinculo != null) ...[
            _VinculoSection(codigo: usuario!.codigoVinculo!),
            const Divider(height: 1),
          ],

          // ── Privacidade ─────────────────────────────────────
          _PrivacidadeSection(settings: settings, notifier: notifier),
          const Divider(height: 1),

          // ── Aparência ───────────────────────────────────────
          _AparenciaSection(settings: settings, notifier: notifier),
          const Divider(height: 1),

          // ── Conta ───────────────────────────────────────────
          _ContaSection(
            onSignOut: () => _confirmSignOut(context, ref),
          ),
          const Divider(height: 1),

          // ── Sobre ───────────────────────────────────────────
          const _SobreSection(),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text(
          'Tem certeza que deseja sair? '
          'Seus dados locais serão mantidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (context.mounted) context.go('/login');
    }
  }
}

// ── Perfil ────────────────────────────────────────────────────────────────

class _PerfilSection extends StatelessWidget {
  const _PerfilSection({required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final iniciais = _iniciais(usuario.nome);
    final tipoLabel =
        usuario.tipo == TipoUsuario.paciente ? 'Paciente' : 'Terapeuta';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor:
                Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              iniciais,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  usuario.nome,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  usuario.email,
                  style:
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tipoLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _iniciais(String nome) {
    final parts = nome.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

// ── Notificações ──────────────────────────────────────────────────────────

class _NotificacoesSection extends StatelessWidget {
  const _NotificacoesSection({
    required this.settings,
    required this.notifier,
  });

  final ConfiguracoesState settings;
  final ConfiguracoesNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Notificações',
          icon: Icons.notifications_outlined,
        ),
        SwitchListTile(
          title: const Text('Notificações ativadas'),
          subtitle: const Text('Receber lembretes e alertas'),
          value: settings.notificacoesAtivadas,
          onChanged: (_) => notifier.toggleNotificacoes(),
        ),
        if (settings.notificacoesAtivadas) ...[
          SwitchListTile(
            title: const Text('Lembrete matinal'),
            subtitle: const Text('Como você está começando o dia?'),
            value: settings.lembretesManha,
            onChanged: (_) => notifier.toggleLembretesManha(),
          ),
          SwitchListTile(
            title: const Text('Lembrete à tarde'),
            subtitle: const Text('Um check-in no meio do dia'),
            value: settings.lembretesTarde,
            onChanged: (_) => notifier.toggleLembretesTarde(),
          ),
          SwitchListTile(
            title: const Text('Lembrete noturno'),
            subtitle: const Text('Como foi seu dia?'),
            value: settings.lembretesNoite,
            onChanged: (_) => notifier.toggleLembretesNoite(),
          ),
        ],
      ],
    );
  }
}

// ── Vínculo (terapeuta) ───────────────────────────────────────────────────

class _VinculoSection extends StatelessWidget {
  const _VinculoSection({required this.codigo});

  final String codigo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Código de vínculo',
          icon: Icons.link_rounded,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Compartilhe este código com seus pacientes',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          codigo,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary,
                                letterSpacing: 3,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_outlined),
                    tooltip: 'Copiar código',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: codigo));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Código copiado!'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Privacidade ───────────────────────────────────────────────────────────

class _PrivacidadeSection extends StatelessWidget {
  const _PrivacidadeSection({
    required this.settings,
    required this.notifier,
  });

  final ConfiguracoesState settings;
  final ConfiguracoesNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Privacidade',
          icon: Icons.lock_outline,
        ),
        SwitchListTile(
          title: const Text('Biometria / PIN'),
          subtitle: const Text(
            'Exigir autenticação para abrir o app',
          ),
          value: settings.usaBiometria,
          onChanged: (_) => notifier.toggleBiometria(),
        ),
      ],
    );
  }
}

// ── Aparência ─────────────────────────────────────────────────────────────

class _AparenciaSection extends StatelessWidget {
  const _AparenciaSection({
    required this.settings,
    required this.notifier,
  });

  final ConfiguracoesState settings;
  final ConfiguracoesNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Aparência',
          icon: Icons.palette_outlined,
        ),
        SwitchListTile(
          title: const Text('Tema escuro'),
          subtitle: const Text('Usar tema escuro no app'),
          value: settings.temaEscuro,
          onChanged: (_) => notifier.toggleTemaEscuro(),
          secondary: Icon(
            settings.temaEscuro
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
          ),
        ),
      ],
    );
  }
}

// ── Conta ─────────────────────────────────────────────────────────────────

class _ContaSection extends StatelessWidget {
  const _ContaSection({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Conta',
          icon: Icons.manage_accounts_outlined,
        ),
        ListTile(
          leading: Icon(
            Icons.logout,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(
            'Sair da conta',
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          onTap: onSignOut,
        ),
      ],
    );
  }
}

// ── Sobre ─────────────────────────────────────────────────────────────────

class _SobreSection extends StatelessWidget {
  const _SobreSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: 'Sobre',
          icon: Icons.info_outline,
        ),
        ListTile(
          title: const Text('Minha Jornada'),
          subtitle: const Text('Versão 1.0.0'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Minha Jornada',
            applicationVersion: '1.0.0',
            applicationLegalese: '© 2026 Minha Jornada',
          ),
        ),
      ],
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

