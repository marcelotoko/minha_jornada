import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/tarefa.dart';
import '../domain/tarefa_repository.dart';

/// Firestore implementation of [TarefaRepository].
final class TarefaRepositoryFirestore implements TarefaRepository {
  TarefaRepositoryFirestore()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Stream<List<Tarefa>> watchAll() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('tarefas')
        .where('pacienteId', isEqualTo: uid)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  @override
  Future<void> responder({
    required String tarefaId,
    required String resposta,
  }) async {
    await _db.collection('tarefas').doc(tarefaId).update({
      'resposta': resposta,
      'respondidoEm': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> toggleItem({
    required String tarefaId,
    required String item,
  }) async {
    final doc = await _db.collection('tarefas').doc(tarefaId).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    final concluidos = List<String>.from(data['itensConcluidos'] as List? ?? []);

    if (concluidos.contains(item)) {
      concluidos.remove(item);
    } else {
      concluidos.add(item);
    }

    await _db.collection('tarefas').doc(tarefaId).update({
      'itensConcluidos': concluidos,
    });
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Tarefa _fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    final respondidoEmTs = data['respondidoEm'] as Timestamp?;
    final prazoTs = data['prazo'] as Timestamp?;
    return Tarefa(
      id: doc.id,
      titulo: data['titulo'] as String,
      descricao: data['descricao'] as String,
      tipo: TipoTarefa.values.byName(data['tipo'] as String),
      criadoEm: (data['criadoEm'] as Timestamp).toDate(),
      prazo: prazoTs?.toDate(),
      resposta: data['resposta'] as String?,
      respondidoEm: respondidoEmTs?.toDate(),
      itensChecklist: List<String>.from(data['itensChecklist'] as List? ?? []),
      itensConcluidos:
          List<String>.from(data['itensConcluidos'] as List? ?? []),
    );
  }
}
