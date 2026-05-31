import 'dart:async';

import '../../registro/domain/registro.dart';
import '../../tarefas/domain/tarefa.dart';
import '../domain/paciente_detalhe.dart';
import '../domain/paciente_repository.dart';
import '../domain/paciente_resumo.dart';

/// In-memory mock of [PacienteRepository] with sample data.
final class PacienteRepositoryMock implements PacienteRepository {
  PacienteRepositoryMock() {
    _seed();
  }

  final List<PacienteResumo> _pacientes = [];
  final _controller =
      StreamController<List<PacienteResumo>>.broadcast();
  final _notas = <String, String>{};

  void _seed() {
    final now = DateTime.now();
    _pacientes.addAll([
      PacienteResumo(
        id: 'p1',
        nome: 'Ana Clara Silva',
        mediaHumor: 3.8,
        totalRegistros: 12,
        ultimoRegistroEm: now.subtract(const Duration(hours: 3)),
        tarefasPendentes: 1,
        temRelatorioNovo: true,
        temAlertaCritico: false,
      ),
      PacienteResumo(
        id: 'p2',
        nome: 'Bruno Mendes',
        mediaHumor: 2.1,
        totalRegistros: 5,
        ultimoRegistroEm: now.subtract(const Duration(hours: 18)),
        tarefasPendentes: 2,
        temRelatorioNovo: false,
        temAlertaCritico: true,
      ),
      PacienteResumo(
        id: 'p3',
        nome: 'Carla Ferreira',
        mediaHumor: 4.5,
        totalRegistros: 20,
        ultimoRegistroEm: now.subtract(const Duration(days: 1)),
        tarefasPendentes: 0,
        temRelatorioNovo: false,
        temAlertaCritico: false,
      ),
      PacienteResumo(
        id: 'p4',
        nome: 'Diego Rocha',
        mediaHumor: 3.2,
        totalRegistros: 8,
        ultimoRegistroEm: now.subtract(const Duration(days: 6)),
        tarefasPendentes: 1,
        temRelatorioNovo: true,
        temAlertaCritico: false,
      ),
    ]);
  }

  void _notify() => _controller.add(List.unmodifiable(_pacientes));

  @override
  Stream<List<PacienteResumo>> watchAll() {
    Future.microtask(_notify);
    return _controller.stream;
  }

  @override
  Future<PacienteDetalhe?> fetchDetalhe(String id) async {
    final resumo = _pacientes.firstWhere(
      (p) => p.id == id,
      orElse: () => throw Exception('Paciente não encontrado'),
    );
    final now = DateTime.now();
    final registros = [
      Registro(
        id: 'r1-$id',
        humor: 4,
        texto: 'Sessão foi ótima hoje.',
        emocoes: ['Alegria', 'Esperança'],
        criadoEm: now.subtract(const Duration(hours: 3)),
      ),
      Registro(
        id: 'r2-$id',
        humor: 2,
        texto: 'Não consegui dormir bem.',
        emocoes: ['Ansiedade', 'Exaustão'],
        gatilhos: ['Sono ruim'],
        criadoEm: now.subtract(const Duration(days: 1)),
      ),
      Registro(
        id: 'r3-$id',
        humor: 3,
        criadoEm: now.subtract(const Duration(days: 2)),
      ),
    ];
    final tarefas = [
      Tarefa(
        id: 'ta1-$id',
        titulo: 'Diário de pensamentos',
        descricao:
            'Registre seus pensamentos automáticos durante a semana.',
        tipo: TipoTarefa.textoLivre,
        criadoEm: now.subtract(const Duration(days: 3)),
        prazo: now.add(const Duration(days: 4)),
      ),
    ];
    return PacienteDetalhe(
      resumo: resumo,
      registros: registros,
      tarefas: tarefas,
      notasPrivadas: _notas[id] ?? '',
    );
  }

  @override
  Future<void> salvarNotas({
    required String pacienteId,
    required String notas,
  }) async {
    _notas[pacienteId] = notas;
  }

  @override
  Future<void> enviarTarefa({
    required String pacienteId,
    required String titulo,
    required String descricao,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final index = _pacientes.indexWhere((p) => p.id == pacienteId);
    if (index == -1) return;
    final p = _pacientes[index];
    _pacientes[index] = PacienteResumo(
      id: p.id,
      nome: p.nome,
      mediaHumor: p.mediaHumor,
      totalRegistros: p.totalRegistros,
      ultimoRegistroEm: p.ultimoRegistroEm,
      tarefasPendentes: p.tarefasPendentes + 1,
      temRelatorioNovo: p.temRelatorioNovo,
      temAlertaCritico: p.temAlertaCritico,
    );
    _notify();
  }
}
