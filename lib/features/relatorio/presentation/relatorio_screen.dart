import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../registro/domain/registro.dart';
import 'relatorio_notifier.dart';

/// Screen for selecting diary entries and sending a report to the
/// therapist.
class RelatorioScreen extends ConsumerWidget {
  const RelatorioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(relatorioNotifierProvider);
    final notifier = ref.read(relatorioNotifierProvider.notifier);

    ref.listen<RelatorioState>(relatorioNotifierProvider, (_, next) {
      if (next.sent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Relatório enviado ao terapeuta! 📤'),
          ),
        );
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed:
                state.selecionados.length == state.registros.length
                    ? notifier.clearSelection
                    : notifier.selectAll,
            child: Text(
              state.selecionados.length == state.registros.length
                  ? 'Desselecionar'
                  : 'Selecionar tudo',
            ),
          ),
        ],
      ),
      body: state.registros.isEmpty
          ? const _EmptyState()
          : Column(
              children: [
                _SelectionSummary(count: state.selecionados.length),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.registros.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final registro = state.registros[index];
                      final isSelected =
                          state.selecionados.contains(registro.id);
                      return _SelectableRegistroCard(
                        registro: registro,
                        isSelected: isSelected,
                        onTap: () => notifier.toggle(registro.id),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: state.selecionados.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed:
                      state.isLoading ? null : notifier.enviar,
                  icon: state.isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(
                    'Enviar ${state.selecionados.length} '
                    'registro(s) ao terapeuta',
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Text(
        count == 0
            ? 'Selecione os registros que deseja compartilhar'
            : '$count registro(s) selecionado(s)',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: count > 0
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _SelectableRegistroCard extends StatelessWidget {
  const _SelectableRegistroCard({
    required this.registro,
    required this.isSelected,
    required this.onTap,
  });

  final Registro registro;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM • HH:mm');
    return Card(
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Text(
                registro.humorEmoji,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateFormat.format(registro.criadoEm),
                      style:
                          Theme.of(context).textTheme.bodySmall,
                    ),
                    if (registro.texto != null)
                      Text(
                        registro.texto!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Checkbox(
                value: isSelected,
                onChanged: (_) => onTap(),
              ),
            ],
          ),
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
          const Text('📤', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Nenhum registro para compartilhar',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Faça alguns registros primeiro.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
