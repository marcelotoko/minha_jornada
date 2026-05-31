import 'dart:async';

import 'package:uuid/uuid.dart';

import '../domain/registro.dart';
import '../domain/registro_repository.dart';

/// In-memory mock of [RegistroRepository] with sample data.
final class RegistroRepositoryMock implements RegistroRepository {
  RegistroRepositoryMock() {
    _seed();
  }

  final _uuid = const Uuid();
  final List<Registro> _registros = [];
  final _controller = StreamController<List<Registro>>.broadcast();

  void _seed() {
    final now = DateTime.now();
    final samples = [
      Registro(
        id: _uuid.v4(),
        humor: 4,
        texto: 'Tive uma boa conversa com um amigo hoje.',
        emocoes: ['Alegria', 'Gratidão'],
        criadoEm: now.subtract(const Duration(hours: 2)),
      ),
      Registro(
        id: _uuid.v4(),
        humor: 2,
        texto: 'Reunião difícil no trabalho.',
        emocoes: ['Ansiedade', 'Frustração'],
        gatilhos: ['Trabalho'],
        criadoEm: now.subtract(const Duration(days: 1)),
      ),
      Registro(
        id: _uuid.v4(),
        humor: 3,
        texto: 'Dia comum, sem grandes emoções.',
        criadoEm: now.subtract(const Duration(days: 2)),
      ),
      Registro(
        id: _uuid.v4(),
        humor: 5,
        texto: 'Fim de semana incrível com a família!',
        emocoes: ['Alegria', 'Amor'],
        criadoEm: now.subtract(const Duration(days: 3)),
      ),
      Registro(
        id: _uuid.v4(),
        humor: 1,
        texto: 'Me senti muito sobrecarregado hoje.',
        emocoes: ['Tristeza', 'Exaustão'],
        gatilhos: ['Trabalho', 'Sono ruim'],
        criadoEm: now.subtract(const Duration(days: 5)),
      ),
    ];
    _registros.addAll(samples);
  }

  void _notify() =>
      _controller.add(List.unmodifiable(_registros));

  @override
  Stream<List<Registro>> watchAll() {
    Future.microtask(_notify);
    return _controller.stream;
  }

  @override
  Stream<List<Registro>> watchByPeriod(
    DateTime from,
    DateTime to,
  ) {
    return watchAll().map(
      (list) => list
          .where(
            (r) =>
                r.criadoEm.isAfter(from) &&
                r.criadoEm.isBefore(to),
          )
          .toList(),
    );
  }

  @override
  Future<Registro> save(Registro registro) async {
    final saved = registro.copyWith(id: _uuid.v4());
    _registros.insert(0, saved);
    _notify();
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    _registros.removeWhere((r) => r.id == id);
    _notify();
  }
}
