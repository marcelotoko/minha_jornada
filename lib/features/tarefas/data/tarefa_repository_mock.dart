import 'dart:async';

import '../domain/tarefa.dart';
import '../domain/tarefa_repository.dart';

/// In-memory mock of [TarefaRepository] with sample data.
final class TarefaRepositoryMock implements TarefaRepository {
  TarefaRepositoryMock() {
    _seed();
  }

  final List<Tarefa> _tarefas = [];
  final _controller = StreamController<List<Tarefa>>.broadcast();

  void _seed() {
    final now = DateTime.now();
    _tarefas.addAll([
      Tarefa(
        id: 't1',
        titulo: 'Registro de pensamentos automáticos',
        descricao:
            'Quando sentir ansiedade, anote o pensamento que surgiu, '
            'a situação em que estava e como se sentiu.',
        tipo: TipoTarefa.textoLivre,
        criadoEm: now.subtract(const Duration(days: 2)),
        prazo: now.add(const Duration(days: 5)),
      ),
      Tarefa(
        id: 't2',
        titulo: 'Prática de respiração diária',
        descricao:
            'Realize a respiração diafragmática por 5 minutos '
            'em cada um dos momentos abaixo.',
        tipo: TipoTarefa.checklist,
        itensChecklist: ['Ao acordar', 'Após o almoço', 'Antes de dormir'],
        itensConcluidos: ['Ao acordar'],
        criadoEm: now.subtract(const Duration(days: 1)),
        prazo: now.add(const Duration(days: 6)),
      ),
      Tarefa(
        id: 't3',
        titulo: 'Carta para o seu eu do passado',
        descricao:
            'Escreva uma carta carinhosa para a versão de você '
            'que estava sofrendo. O que você diria para ela?',
        tipo: TipoTarefa.textoLivre,
        criadoEm: now.subtract(const Duration(days: 7)),
        resposta: 'Querida eu, você passou por muita coisa difícil...',
        respondidoEm: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }

  void _notify() => _controller.add(List.unmodifiable(_tarefas));

  @override
  Stream<List<Tarefa>> watchAll() {
    Future.microtask(_notify);
    return _controller.stream;
  }

  @override
  Future<void> responder({
    required String tarefaId,
    required String resposta,
  }) async {
    final index = _tarefas.indexWhere((t) => t.id == tarefaId);
    if (index == -1) return;
    _tarefas[index] = _tarefas[index].copyWith(
      resposta: resposta,
      respondidoEm: DateTime.now(),
    );
    _notify();
  }

  @override
  Future<void> toggleItem({
    required String tarefaId,
    required String item,
  }) async {
    final index = _tarefas.indexWhere((t) => t.id == tarefaId);
    if (index == -1) return;
    final tarefa = _tarefas[index];
    final concluidos = List<String>.from(tarefa.itensConcluidos);
    if (concluidos.contains(item)) {
      concluidos.remove(item);
    } else {
      concluidos.add(item);
    }
    _tarefas[index] = tarefa.copyWith(itensConcluidos: concluidos);
    _notify();
  }
}
