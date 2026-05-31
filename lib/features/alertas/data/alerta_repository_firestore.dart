import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/alerta.dart';
import '../domain/alerta_repository.dart';

/// Firestore implementation of [AlertaRepository].
final class AlertaRepositoryFirestore implements AlertaRepository {
  AlertaRepositoryFirestore()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Stream<List<Alerta>> watchAll() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('alertas')
        .where('terapeutaId', isEqualTo: uid)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  @override
  Future<void> marcarLido(String id) async {
    await _db.collection('alertas').doc(id).update({'lido': true});
  }

  @override
  Future<void> marcarTodosLidos() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snap = await _db
        .collection('alertas')
        .where('terapeutaId', isEqualTo: uid)
        .where('lido', isEqualTo: false)
        .get();

    if (snap.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'lido': true});
    }
    await batch.commit();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Alerta _fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Alerta(
      id: doc.id,
      pacienteId: data['pacienteId'] as String,
      pacienteNome: data['pacienteNome'] as String,
      nivel: AlertaNivel.values.byName(data['nivel'] as String),
      mensagem: data['mensagem'] as String,
      criadoEm: (data['criadoEm'] as Timestamp).toDate(),
      lido: data['lido'] as bool? ?? false,
    );
  }
}
