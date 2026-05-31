/// Represents the type of therapeutic task.
enum TipoTarefa { textoLivre, checklist, monitoramento, exercicio }

/// Represents a task sent by the therapist.
class Tarefa {
  const Tarefa({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.tipo,
    required this.criadoEm,
    this.prazo,
    this.resposta,
    this.respondidoEm,
    this.itensChecklist = const [],
    this.itensConcluidos = const [],
  });

  final String id;
  final String titulo;
  final String descricao;
  final TipoTarefa tipo;
  final DateTime criadoEm;
  final DateTime? prazo;
  final String? resposta;
  final DateTime? respondidoEm;
  final List<String> itensChecklist;
  final List<String> itensConcluidos;

  bool get respondida => respondidoEm != null;

  bool get vencida =>
      prazo != null && prazo!.isBefore(DateTime.now()) && !respondida;

  Tarefa copyWith({
    String? id,
    String? titulo,
    String? descricao,
    TipoTarefa? tipo,
    DateTime? criadoEm,
    DateTime? prazo,
    String? resposta,
    DateTime? respondidoEm,
    List<String>? itensChecklist,
    List<String>? itensConcluidos,
  }) =>
      Tarefa(
        id: id ?? this.id,
        titulo: titulo ?? this.titulo,
        descricao: descricao ?? this.descricao,
        tipo: tipo ?? this.tipo,
        criadoEm: criadoEm ?? this.criadoEm,
        prazo: prazo ?? this.prazo,
        resposta: resposta ?? this.resposta,
        respondidoEm: respondidoEm ?? this.respondidoEm,
        itensChecklist: itensChecklist ?? this.itensChecklist,
        itensConcluidos: itensConcluidos ?? this.itensConcluidos,
      );
}
