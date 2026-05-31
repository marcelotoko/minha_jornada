import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/registro.dart';
import '../domain/registro_repository.dart';

/// Firestore implementation of [RegistroRepository].
final class RegistroRepositoryFirestore implements RegistroRepository {
  RegistroRepositoryFirestore()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Stream<List<Registro>> watchAll() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('registros')
        .where('pacienteId', isEqualTo: uid)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  @override
  Stream<List<Registro>> watchByPeriod(DateTime from, DateTime to) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('registros')
        .where('pacienteId', isEqualTo: uid)
        .where('criadoEm', isGreaterThan: Timestamp.fromDate(from))
        .where('criadoEm', isLessThan: Timestamp.fromDate(to))
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  @override
  Future<Registro> save(Registro registro) async {
    final uid = _auth.currentUser?.uid ?? '';
    final docRef = _db.collection('registros').doc();
    final withId = registro.copyWith(id: docRef.id);
    await docRef.set(_toMap(withId, uid));
    return withId;
  }

  @override
  Future<void> delete(String id) async {
    await _db.collection('registros').doc(id).delete();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Registro _fromDoc(DocumentSnapshot doc) {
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

  Map<String, dynamic> _toMap(Registro r, String uid) {
    return {
      'pacienteId': uid,
      'humor': r.humor,
      'texto': r.texto,
      'emocoes': r.emocoes,
      'gatilhos': r.gatilhos,
      'tags': r.tags,
      'compartilhado': r.compartilhado,
      'criadoEm': Timestamp.fromDate(r.criadoEm),
    };
  }
}
