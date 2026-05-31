import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/relatorio.dart';
import '../domain/relatorio_repository.dart';

/// Firestore implementation of [RelatorioRepository].
final class RelatorioRepositoryFirestore implements RelatorioRepository {
  RelatorioRepositoryFirestore()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Future<List<Relatorio>> fetchAll() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];

    final snap = await _db
        .collection('relatorios')
        .where('pacienteId', isEqualTo: uid)
        .orderBy('enviadoEm', descending: true)
        .get();

    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Future<Relatorio> enviar({
    required List<String> registroIds,
    required DateTime periodoInicio,
    required DateTime periodoFim,
  }) async {
    final uid = _auth.currentUser?.uid ?? '';
    final docRef = _db.collection('relatorios').doc();
    final resumo = '${registroIds.length} registro(s) compartilhado(s).';
    final now = DateTime.now();

    await docRef.set({
      'pacienteId': uid,
      'registroIds': registroIds,
      'periodoInicio': Timestamp.fromDate(periodoInicio),
      'periodoFim': Timestamp.fromDate(periodoFim),
      'enviadoEm': FieldValue.serverTimestamp(),
      'resumo': resumo,
    });

    return Relatorio(
      id: docRef.id,
      registroIds: registroIds,
      periodoInicio: periodoInicio,
      periodoFim: periodoFim,
      enviadoEm: now,
      resumo: resumo,
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Relatorio _fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Relatorio(
      id: doc.id,
      registroIds: List<String>.from(data['registroIds'] as List? ?? []),
      periodoInicio: (data['periodoInicio'] as Timestamp).toDate(),
      periodoFim: (data['periodoFim'] as Timestamp).toDate(),
      enviadoEm: (data['enviadoEm'] as Timestamp).toDate(),
      resumo: data['resumo'] as String?,
    );
  }
}
