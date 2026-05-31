import 'dart:async';

import '../domain/alerta.dart';
import '../domain/alerta_repository.dart';

/// In-memory mock of [AlertaRepository] with sample data.
final class AlertaRepositoryMock implements AlertaRepository {
  AlertaRepositoryMock() {
    _seed();
  }

  final List<Alerta> _alertas = [];
  final _controller = StreamController<List<Alerta>>.broadcast();

  void _seed() {
    final now = DateTime.now();
    _alertas.addAll([
      Alerta(
        id: 'a1',
        pacienteId: 'p2',
        pacienteNome: 'Bruno Mendes',
        nivel: AlertaNivel.critico,
        mensagem:
            'Registrou humor muito baixo (1/5): '
            '"Me senti completamente desesperado hoje."',
        criadoEm: now.subtract(const Duration(hours: 2)),
      ),
      Alerta(
        id: 'a2',
        pacienteId: 'p4',
        pacienteNome: 'Diego Rocha',
        nivel: AlertaNivel.atencao,
        mensagem: 'Sem registros há 6 dias.',
        criadoEm: now.subtract(const Duration(hours: 5)),
      ),
      Alerta(
        id: 'a3',
        pacienteId: 'p1',
        pacienteNome: 'Ana Clara Silva',
        nivel: AlertaNivel.informativo,
        mensagem: 'Enviou um novo relatório.',
        criadoEm: now.subtract(const Duration(hours: 8)),
        lido: true,
      ),
      Alerta(
        id: 'a4',
        pacienteId: 'p3',
        pacienteNome: 'Carla Ferreira',
        nivel: AlertaNivel.informativo,
        mensagem: 'Respondeu à tarefa "Diário de pensamentos".',
        criadoEm: now.subtract(const Duration(days: 1)),
        lido: true,
      ),
    ]);
  }

  void _notify() => _controller.add(List.unmodifiable(_alertas));

  @override
  Stream<List<Alerta>> watchAll() {
    Future.microtask(_notify);
    return _controller.stream;
  }

  @override
  Future<void> marcarLido(String id) async {
    final index = _alertas.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alertas[index] = _alertas[index].copyWith(lido: true);
      _notify();
    }
  }

  @override
  Future<void> marcarTodosLidos() async {
    for (var i = 0; i < _alertas.length; i++) {
      _alertas[i] = _alertas[i].copyWith(lido: true);
    }
    _notify();
  }
}
