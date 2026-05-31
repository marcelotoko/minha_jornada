import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../registro/domain/registro.dart';
import '../../tarefas/domain/tarefa.dart';
import '../domain/paciente_providers.dart';
import '../domain/paciente_resumo.dart';
import 'nova_tarefa_sheet.dart';

/// Therapist's patient detail screen with tabs for records,
/// tasks and notes.
class PacienteDetalheScreen extends ConsumerStatefulWidget {
  const PacienteDetalheScreen({
    super.key,
    required this.pacienteId,
  });

  final String pacienteId;

  @override
  ConsumerState<PacienteDetalheScreen> createState() =>
      _PacienteDetalheScreenState();
}

class _PacienteDetalheScreenState
    extends ConsumerState<PacienteDetalheScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _notasController = TextEditingController();
  bool _notasSalvas = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detalheAsync =
        ref.watch(pacienteDetalheProvider(widget.pacienteId));

    return detalheAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Erro: $e')),
      ),
      data: (detalhe) {
        if (detalhe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
                child: Text('Paciente não encontrado')),
          );
        }
        if (_notasController.text.isEmpty &&
            detalhe.notasPrivadas.isNotEmpty) {
          _notasController.text = detalhe.notasPrivadas;
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(detalhe.resumo.nome),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(
                  icon: Icon(Icons.book_outlined),
                  text: 'Registros',
                ),
                Tab(
                  icon: Icon(Icons.task_outlined),
                  text: 'Tarefas',
                ),
                Tab(
                  icon: Icon(Icons.notes_outlined),
                  text: 'Notas',
                ),
              ],
            ),
          ),
          floatingActionButton: _tabController.index == 1
              ? FloatingActionButton.extended(
                  onPressed: () =>
                      _showNovaTarefaSheet(context, detalhe.resumo),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova tarefa'),
                )
              : null,
          body: TabBarView(
            controller: _tabController,
            children: [
              _RegistrosTab(registros: detalhe.registros),
              _TarefasTab(
                tarefas: detalhe.tarefas,
                paciente: detalhe.resumo,
                onNovaTarefa: () =>
                    _showNovaTarefaSheet(context, detalhe.resumo),
              ),
              _NotasTab(
                controller: _notasController,
                salvo: _notasSalvas,
                onSalvar: () => _salvarNotas(detalhe.resumo.id),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNovaTarefaSheet(
    BuildContext context,
    PacienteResumo resumo,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => NovaTarefaSheet(paciente: resumo),
    );
  }

  Future<void> _salvarNotas(String pacienteId) async {
    await ref.read(pacienteRepositoryProvider).salvarNotas(
          pacienteId: pacienteId,
          notas: _notasController.text,
        );
    if (!mounted) return;
    setState(() => _notasSalvas = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notas salvas!')),
    );
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _notasSalvas = false);
  }
}

class _RegistrosTab extends StatelessWidget {
  const _RegistrosTab({required this.registros});

  final List<Registro> registros;

  @override
  Widget build(BuildContext context) {
    if (registros.isEmpty) {
      return const Center(
          child: Text('Nenhum registro compartilhado.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: registros.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final r = registros[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.humorEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            r.humorLabel,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    color: r.humorColor),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('dd/MM HH:mm')
                                .format(r.criadoEm),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),
                        ],
                      ),
                      if (r.texto != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          r.texto!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium,
                        ),
                      ],
                      if (r.emocoes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          children: r.emocoes
                              .map(
                                (e) => Chip(
                                  label: Text(e),
                                  labelStyle: const TextStyle(
                                      fontSize: 11),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize
                                          .shrinkWrap,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TarefasTab extends StatelessWidget {
  const _TarefasTab({
    required this.tarefas,
    required this.paciente,
    required this.onNovaTarefa,
  });

  final List<Tarefa> tarefas;
  final PacienteResumo paciente;
  final VoidCallback onNovaTarefa;

  @override
  Widget build(BuildContext context) {
    if (tarefas.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('Nenhuma tarefa enviada ainda.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onNovaTarefa,
              icon: const Icon(Icons.add),
              label: const Text('Criar tarefa'),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tarefas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final t = tarefas[index];
        return Card(
          child: ListTile(
            leading: Icon(
              t.respondida
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: t.respondida
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
            ),
            title: Text(t.titulo),
            subtitle: t.resposta != null
                ? Text(
                    t.resposta!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : Text(
                    t.prazo != null
                        ? 'Prazo: ${DateFormat('dd/MM').format(t.prazo!)}'
                        : 'Sem prazo',
                    style:
                        Theme.of(context).textTheme.bodySmall,
                  ),
            trailing: t.respondida
                ? Chip(
                    label: const Text('Respondida'),
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                  )
                : null,
          ),
        );
      },
    );
  }
}

class _NotasTab extends StatelessWidget {
  const _NotasTab({
    required this.controller,
    required this.salvo,
    required this.onSalvar,
  });

  final TextEditingController controller;
  final bool salvo;
  final VoidCallback onSalvar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: Theme.of(context)
                .colorScheme
                .secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: Theme.of(context)
                        .colorScheme
                        .onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notas privadas — visíveis apenas para você.',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText:
                    'Observações clínicas, hipóteses, '
                    'plano terapêutico...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onSalvar,
            icon: Icon(
              salvo ? Icons.check : Icons.save_outlined,
            ),
            label: Text(salvo ? 'Salvo!' : 'Salvar notas'),
          ),
        ],
      ),
    );
  }
}
