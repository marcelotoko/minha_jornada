import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/tarefa.dart';
import '../domain/tarefa_providers.dart';
import 'tarefa_detalhe_screen.dart';

/// Screen showing all therapeutic tasks grouped by status.
class TarefasScreen extends ConsumerWidget {
  const TarefasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tarefasAsync = ref.watch(tarefasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Tarefas'),
        centerTitle: true,
      ),
      body: tarefasAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (tarefas) {
          if (tarefas.isEmpty) {
            return const _EmptyState();
          }
          final pendentes =
              tarefas.where((t) => !t.respondida).toList();
          final concluidas =
              tarefas.where((t) => t.respondida).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (pendentes.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Pendentes',
                  count: pendentes.length,
                ),
                const SizedBox(height: 8),
                ...pendentes.map((t) => _TarefaCard(tarefa: t)),
              ],
              if (concluidas.isNotEmpty) ...[
                const SizedBox(height: 16),
                _SectionHeader(
                  title: 'Concluídas',
                  count: concluidas.length,
                  muted: true,
                ),
                const SizedBox(height: 8),
                ...concluidas.map((t) => _TarefaCard(tarefa: t)),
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

class _TarefaCard extends StatelessWidget {
  const _TarefaCard({required this.tarefa});

  final Tarefa tarefa;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TarefaDetalheScreen(tarefa: tarefa),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _TipoIcon(tipo: tarefa.tipo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tarefa.titulo,
                      style:
                          Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tarefa.prazo != null &&
                        !tarefa.respondida) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Prazo: '
                        '${DateFormat('dd/MM').format(tarefa.prazo!)}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: tarefa.vencida
                                  ? Theme.of(context)
                                      .colorScheme
                                      .error
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                tarefa.respondida
                    ? Icons.check_circle_outline
                    : Icons.chevron_right,
                color: tarefa.respondida
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipoIcon extends StatelessWidget {
  const _TipoIcon({required this.tipo});

  final TipoTarefa tipo;

  @override
  Widget build(BuildContext context) {
    final icon = switch (tipo) {
      TipoTarefa.textoLivre => Icons.edit_note,
      TipoTarefa.checklist => Icons.checklist,
      TipoTarefa.monitoramento => Icons.mood,
      TipoTarefa.exercicio => Icons.self_improvement,
    };
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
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
          const Text('✅', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Nenhuma tarefa por enquanto',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Seu terapeuta enviará tarefas em breve.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
