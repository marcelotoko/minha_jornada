import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/alerta.dart';
import '../domain/alerta_providers.dart';

/// Screen showing all therapist alerts grouped by read status.
class AlertasScreen extends ConsumerWidget {
  const AlertasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertasAsync = ref.watch(alertasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(alertaRepositoryProvider).marcarTodosLidos(),
            child: const Text('Marcar todos como lidos'),
          ),
        ],
      ),
      body: alertasAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (alertas) {
          if (alertas.isEmpty) {
            return const _EmptyState();
          }
          final naoLidos = alertas.where((a) => !a.lido).toList();
          final lidos = alertas.where((a) => a.lido).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (naoLidos.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Novos',
                  count: naoLidos.length,
                ),
                const SizedBox(height: 8),
                ...naoLidos.map((a) => _AlertaCard(alerta: a)),
              ],
              if (lidos.isNotEmpty) ...[
                const SizedBox(height: 16),
                _SectionHeader(
                  title: 'Anteriores',
                  count: lidos.length,
                  muted: true,
                ),
                const SizedBox(height: 8),
                ...lidos.map((a) => _AlertaCard(alerta: a)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    this.muted = false,
  });

  final String title;
  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final color = muted
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: color),
        ),
        const SizedBox(width: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(fontSize: 12, color: color),
          ),
        ),
      ],
    );
  }
}

class _AlertaCard extends ConsumerWidget {
  const _AlertaCard({required this.alerta});

  final Alerta alerta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, color) = switch (alerta.nivel) {
      AlertaNivel.critico => (
          Icons.warning_rounded,
          Theme.of(context).colorScheme.error,
        ),
      AlertaNivel.atencao => (
          Icons.info_outline_rounded,
          const Color(0xFFFF7043),
        ),
      AlertaNivel.informativo => (
          Icons.notifications_outlined,
          Theme.of(context).colorScheme.primary,
        ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: alerta.lido ? null : color.withAlpha(10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: alerta.lido
            ? BorderSide.none
            : BorderSide(color: color.withAlpha(80)),
      ),
      child: InkWell(
        onTap: alerta.lido
            ? null
            : () => ref
                .read(alertaRepositoryProvider)
                .marcarLido(alerta.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          alerta.pacienteNome,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                fontWeight: alerta.lido
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          _formatDate(alerta.criadoEm),
                          style:
                              Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alerta.mensagem,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: alerta.lido
                                ? Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                : null,
                          ),
                    ),
                    if (!alerta.lido) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Toque para marcar como lido',
                        style: TextStyle(
                          fontSize: 11,
                          color: color,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!alerta.lido)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 8, top: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inHours < 1) return 'Agora';
    if (diff.inHours < 24) return 'Há ${diff.inHours}h';
    return DateFormat('dd/MM').format(date);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔔', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Nenhum alerta',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Você será notificado sobre eventos importantes'
            ' dos seus pacientes.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
