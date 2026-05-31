import 'package:uuid/uuid.dart';

import '../domain/relatorio.dart';
import '../domain/relatorio_repository.dart';

/// In-memory mock of [RelatorioRepository].
final class RelatorioRepositoryMock implements RelatorioRepository {
  final _relatorios = <Relatorio>[];
  final _uuid = const Uuid();

  @override
  Future<List<Relatorio>> fetchAll() async =>
      List.unmodifiable(_relatorios);

  @override
  Future<Relatorio> enviar({
    required List<String> registroIds,
    required DateTime periodoInicio,
    required DateTime periodoFim,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final relatorio = Relatorio(
      id: _uuid.v4(),
      registroIds: registroIds,
      periodoInicio: periodoInicio,
      periodoFim: periodoFim,
      enviadoEm: DateTime.now(),
      resumo: '${registroIds.length} registro(s) compartilhado(s).',
    );
    _relatorios.add(relatorio);
    return relatorio;
  }
}
