import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../alertas/domain/alerta.dart';
import '../../registro/domain/registro.dart';
import '../../tarefas/domain/tarefa.dart';
import '../domain/paciente_detalhe.dart';
import '../domain/paciente_repository.dart';
import '../domain/paciente_resumo.dart';

/// Firestore implementation of [PacienteRepository].
final class PacienteRepositoryFirestore implements PacienteRepository {
  PacienteRepositoryFirestore()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Stream<List<PacienteResumo>> watchAll() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('vinculos')
        .where('terapeutaId', isEqualTo: uid)
        .snapshots()
        .asyncMap((snap) async {
      if (snap.docs.isEmpty) return <PacienteResumo>[];

      final futures = snap.docs.map((vinculo) async {
        final pacienteId = vinculo.data()['pacienteId'] as String;
        return _buildResumo(pacienteId);
      });

      final results = await Future.wait(futures);
      return results.whereType<PacienteResumo>().toList();
    });
  }

  @override
  Future<PacienteDetalhe?> fetchDetalhe(String id) async {
    final terapeutaId = _auth.currentUser?.uid;
    if (terapeutaId == null) return null;

    final results = await Future.wait([
      _db.collection('usuarios').doc(id).get(),
      _db
          .collection('registros')
          .where('pacienteId', isEqualTo: id)
          .orderBy('criadoEm', descending: true)
          .limit(10)
          .get(),
      _db
          .collection('tarefas')
          .where('pacienteId', isEqualTo: id)
          .where('respondidoEm', isNull: true)
          .get(),
      _db.collection('notas').doc('${terapeutaId}_$id').get(),
    ]);

    final usuarioDoc = results[0] as DocumentSnapshot;
    if (!usuarioDoc.exists) return null;

    final registrosSnap = results[1] as QuerySnapshot;
    final tarefasSnap = results[2] as QuerySnapshot;
    final notasDoc = results[3] as DocumentSnapshot;

    final registros =
        registrosSnap.docs.map(_registroFromDoc).toList();
    final tarefas = tarefasSnap.docs.map(_tarefaFromDoc).toList();

    final mediaHumor = registros.isEmpty
        ? 0.0
        : registros.map((r) => r.humor).reduce((a, b) => a + b) /
            registros.length;

    final userData = usuarioDoc.data()! as Map<String, dynamic>;
    final resumo = PacienteResumo(
      id: id,
      nome: userData['nome'] as String,
      mediaHumor: mediaHumor,
      totalRegistros: registros.length,
      ultimoRegistroEm: registros.isEmpty ? null : registros.first.criadoEm,
      tarefasPendentes: tarefas.length,
      temRelatorioNovo: false,
    );

    String notas = '';
    if (notasDoc.exists) {
      final notasData = notasDoc.data() as Map<String, dynamic>?;
      notas = notasData?['notas'] as String? ?? '';
    }

    return PacienteDetalhe(
      resumo: resumo,
      registros: registros,
      tarefas: tarefas,
      notasPrivadas: notas,
    );
  }

  @override
  Future<void> salvarNotas({
    required String pacienteId,
    required String notas,
  }) async {
    final terapeutaId = _auth.currentUser?.uid;
    if (terapeutaId == null) return;

    await _db
        .collection('notas')
        .doc('${terapeutaId}_$pacienteId')
        .set({
      'notas': notas,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> enviarTarefa({
    required String pacienteId,
    required String titulo,
    required String descricao,
  }) async {
    final terapeutaId = _auth.currentUser?.uid;
    if (terapeutaId == null) return;

    await _db.collection('tarefas').add({
      'pacienteId': pacienteId,
      'terapeutaId': terapeutaId,
      'titulo': titulo,
      'descricao': descricao,
      'tipo': TipoTarefa.textoLivre.name,
      'resposta': null,
      'respondidoEm': null,
      'itensChecklist': <String>[],
      'itensConcluidos': <String>[],
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<PacienteResumo?> _buildResumo(String pacienteId) async {
    final results = await Future.wait([
      _db.collection('usuarios').doc(pacienteId).get(),
      _db
          .collection('registros')
          .where('pacienteId', isEqualTo: pacienteId)
          .orderBy('criadoEm', descending: true)
          .limit(30)
          .get(),
      _db
          .collection('tarefas')
          .where('pacienteId', isEqualTo: pacienteId)
          .where('respondidoEm', isNull: true)
          .get(),
      _db
          .collection('alertas')
          .where('pacienteId', isEqualTo: pacienteId)
          .where('nivel', isEqualTo: AlertaNivel.critico.name)
          .where('lido', isEqualTo: false)
          .limit(1)
          .get(),
    ]);

    final usuarioDoc = results[0] as DocumentSnapshot;
    if (!usuarioDoc.exists) return null;

    final registrosSnap = results[1] as QuerySnapshot;
    final tarefasSnap = results[2] as QuerySnapshot;
    final alertasCriticosSnap = results[3] as QuerySnapshot;

    final userData = usuarioDoc.data()! as Map<String, dynamic>;

    final humores = registrosSnap.docs
        .map((d) => (d.data() as Map<String, dynamic>)['humor'] as int)
        .toList();
    final mediaHumor = humores.isEmpty
        ? 0.0
        : humores.reduce((a, b) => a + b) / humores.length;

    DateTime? ultimoRegistroEm;
    if (registrosSnap.docs.isNotEmpty) {
      final ts = (registrosSnap.docs.first.data()
          as Map<String, dynamic>)['criadoEm'] as Timestamp?;
      ultimoRegistroEm = ts?.toDate();
    }

    return PacienteResumo(
      id: pacienteId,
      nome: userData['nome'] as String,
      mediaHumor: mediaHumor,
      totalRegistros: registrosSnap.docs.length,
      ultimoRegistroEm: ultimoRegistroEm,
      tarefasPendentes: tarefasSnap.docs.length,
      temRelatorioNovo: false,
      temAlertaCritico: alertasCriticosSnap.docs.isNotEmpty,
    );
  }

  Registro _registroFromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Registro(
      id: doc.id,
      humor: data['humor'] as int,
      texto: data['texto'] as String?,
      emocoes: List<String>.from(data['emocoes'] as List? ?? []),
      gatilhos: List<String>.from(data['gatilhos'] as List? ?? []),
      tags: List<String>.from(data['tags'] as List? ?? []),
      compartilhado: data['compartilhado'] as bool? ?? false,
      criadoEm: (data['criadoEm'] as Timestamp).toDate(),
    );
  }

  Tarefa _tarefaFromDoc(DocumentSnapshot doc) {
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
      itensChecklist:
          List<String>.from(data['itensChecklist'] as List? ?? []),
      itensConcluidos:
          List<String>.from(data['itensConcluidos'] as List? ?? []),
    );
  }
}
