import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/tarefa.dart';
import '../domain/tarefa_providers.dart';

/// Detail screen for a therapeutic task, allowing the patient to respond.
class TarefaDetalheScreen extends ConsumerStatefulWidget {
  const TarefaDetalheScreen({super.key, required this.tarefa});

  final Tarefa tarefa;

  @override
  ConsumerState<TarefaDetalheScreen> createState() =>
      _TarefaDetalheScreenState();
}

class _TarefaDetalheScreenState
    extends ConsumerState<TarefaDetalheScreen> {
  final _respostaController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.tarefa.resposta != null) {
      _respostaController.text = widget.tarefa.resposta!;
    }
  }

  @override
  void dispose() {
    _respostaController.dispose();
    super.dispose();
  }

  Future<void> _responder() async {
    if (_respostaController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    await ref.read(tarefaRepositoryProvider).responder(
          tarefaId: widget.tarefa.id,
          resposta: _respostaController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resposta enviada! ✅')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tarefa = widget.tarefa;
    final dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');

    return Scaffold(
      appBar: AppBar(title: Text(tarefa.titulo)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Recebida em',
              value: dateFormat.format(tarefa.criadoEm),
            ),
            if (tarefa.prazo != null)
              _InfoRow(
                icon: Icons.event_outlined,
                label: 'Prazo',
                value: dateFormat.format(tarefa.prazo!),
                valueColor: tarefa.vencida
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            const SizedBox(height: 20),
            Text(
              'Descrição',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              tarefa.descricao,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (tarefa.tipo == TipoTarefa.checklist &&
                tarefa.itensChecklist.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Itens',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...tarefa.itensChecklist.map(
                (item) => CheckboxListTile(
                  title: Text(item),
                  value: tarefa.itensConcluidos.contains(item),
                  onChanged: tarefa.respondida
                      ? null
                      : (_) => ref
                          .read(tarefaRepositoryProvider)
                          .toggleItem(
                            tarefaId: tarefa.id,
                            item: item,
                          ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            if (!tarefa.respondida) ...[
              const SizedBox(height: 24),
              Text(
                'Sua resposta',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _respostaController,
                decoration: const InputDecoration(
                  hintText: 'Escreva sua resposta aqui...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSaving ? null : _responder,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enviar resposta'),
              ),
            ] else ...[
              const SizedBox(height: 24),
              Card(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color:
                                Theme.of(context).colorScheme.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Respondida',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tarefa.resposta ?? '',
                        style:
                            Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
