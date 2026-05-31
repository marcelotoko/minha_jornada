import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/paciente_providers.dart';
import '../domain/paciente_resumo.dart';
import 'paciente_detalhe_screen.dart';

/// Therapist's main screen — lists all linked patients.
class PacientesScreen extends ConsumerWidget {
  const PacientesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pacientes = ref.watch(pacientesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Pacientes'),
        centerTitle: true,
      ),
      body: pacientes.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (lista) {
          if (lista.isEmpty) return const _EmptyState();
          final sorted = [...lista]
            ..sort((a, b) {
              if (a.temAlertaCritico != b.temAlertaCritico) {
                return a.temAlertaCritico ? -1 : 1;
              }
              final aDate =
                  a.ultimoRegistroEm ?? DateTime(2000);
              final bDate =
                  b.ultimoRegistroEm ?? DateTime(2000);
              return bDate.compareTo(aDate);
            });
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sorted.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: 8),
            itemBuilder: (context, index) =>
                _PacienteCard(paciente: sorted[index]),
          );
        },
      ),
    );
  }
}

class _PacienteCard extends StatelessWidget {
  const _PacienteCard({required this.paciente});

  final PacienteResumo paciente;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                PacienteDetalheScreen(pacienteId: paciente.id),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _Avatar(paciente: paciente),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paciente.nome,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall,
                    ),
                    const SizedBox(height: 4),
                    _HumorIndicator(media: paciente.mediaHumor),
                    const SizedBox(height: 4),
                    _LastEntry(
                        date: paciente.ultimoRegistroEm),
                  ],
                ),
              ),
              _Badges(paciente: paciente),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.paciente});

  final PacienteResumo paciente;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor:
              Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            paciente.iniciaisNome,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (paciente.temAlertaCritico)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HumorIndicator extends StatelessWidget {
  const _HumorIndicator({required this.media});

  final double media;

  @override
  Widget build(BuildContext context) {
    final emoji = switch (media) {
      >= 4.5 => '😁',
      >= 3.5 => '🙂',
      >= 2.5 => '😐',
      >= 1.5 => '😟',
      _ => '😢',
    };
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 4),
        Text(
          'Humor médio: ${media.toStringAsFixed(1)}',
          style:
              Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
        ),
      ],
    );
  }
}

class _LastEntry extends StatelessWidget {
  const _LastEntry({required this.date});

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    if (date == null) {
      return Text(
        'Nenhum registro ainda',
        style:
            Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
      );
    }
    final diff = DateTime.now().difference(date!);
    final label = switch (diff) {
      Duration(inHours: < 1) => 'Há poucos minutos',
      Duration(inHours: < 24) => 'Há ${diff.inHours}h',
      Duration(inDays: < 7) => 'Há ${diff.inDays} dia(s)',
      _ => DateFormat('dd/MM/yyyy').format(date!),
    };
    return Text(
      'Último registro: $label',
      style:
          Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant,
              ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.paciente});

  final PacienteResumo paciente;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (paciente.temRelatorioNovo)
          _Badge(
            label: 'Relatório',
            color: Theme.of(context).colorScheme.primary,
          ),
        if (paciente.tarefasPendentes > 0)
          _Badge(
            label: '${paciente.tarefasPendentes} tarefa(s)',
            color: Theme.of(context).colorScheme.secondary,
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.bold,
        ),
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
          const Text('👥', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Nenhum paciente vinculado',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Compartilhe seu código de vínculo com seus pacientes.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
