import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/editor_models.dart';

class FirestoreEditorRepository {
  FirestoreEditorRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _packs =>
      _db.collection('question_packs');

  Stream<List<EditorPack>> watchPacks() {
    return _packs.snapshots().map((QuerySnapshot<Map<String, dynamic>> s) {
      final List<EditorPack> list = s.docs.map(_packFromDoc).toList();
      list.sort((EditorPack a, EditorPack b) => a.title.compareTo(b.title));
      return list;
    });
  }

  Stream<EditorPack?> watchPack(String packId) {
    return _packs.doc(packId).snapshots().map((DocumentSnapshot<Map<String, dynamic>> d) {
      if (!d.exists || d.data() == null) {
        return null;
      }
      return _packFromDoc(d);
    });
  }

  Stream<List<EditorQuestion>> watchQuestions(String packId) {
    return _packs
        .doc(packId)
        .collection('questions')
        .orderBy(FieldPath.documentId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> s) {
      return s.docs.map(_questionFromDoc).toList();
    });
  }

  Future<String> createPack({
    required String title,
    required String topic,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _packs.doc();
    await ref.set(<String, dynamic>{
      'title': title.trim(),
      'topic': topic.trim(),
      'questionCount': 0,
    });
    return ref.id;
  }

  Future<void> updatePack({
    required String packId,
    required String title,
    required String topic,
  }) async {
    await _packs.doc(packId).update(<String, dynamic>{
      'title': title.trim(),
      'topic': topic.trim(),
    });
  }

  Future<void> deletePack(String packId) async {
    final QuerySnapshot<Map<String, dynamic>> questions = await _packs
        .doc(packId)
        .collection('questions')
        .get();

    WriteBatch batch = _db.batch();
    int ops = 0;
    for (final QueryDocumentSnapshot<Map<String, dynamic>> q in questions.docs) {
      batch.delete(q.reference);
      ops++;
      if (ops >= 450) {
        await batch.commit();
        batch = _db.batch();
        ops = 0;
      }
    }
    batch.delete(_packs.doc(packId));
    await batch.commit();
  }

  Future<void> addQuestion({
    required String packId,
    required String text,
    required List<String> options,
    required int correctIndex,
  }) async {
    final DocumentReference<Map<String, dynamic>> packRef = _packs.doc(packId);
    final DocumentReference<Map<String, dynamic>> qRef =
        packRef.collection('questions').doc();
    final WriteBatch batch = _db.batch();
    batch.set(qRef, <String, dynamic>{
      'text': text.trim(),
      'options': options,
      'correctIndex': correctIndex,
    });
    batch.update(packRef, <String, dynamic>{
      'questionCount': FieldValue.increment(1),
    });
    await batch.commit();
  }

  Future<void> updateQuestion({
    required String packId,
    required String questionId,
    required String text,
    required List<String> options,
    required int correctIndex,
  }) async {
    await _packs.doc(packId).collection('questions').doc(questionId).update(
      <String, dynamic>{
        'text': text.trim(),
        'options': options,
        'correctIndex': correctIndex,
      },
    );
  }

  Future<void> deleteQuestion({
    required String packId,
    required String questionId,
  }) async {
    final DocumentReference<Map<String, dynamic>> packRef = _packs.doc(packId);
    final DocumentReference<Map<String, dynamic>> qRef =
        packRef.collection('questions').doc(questionId);
    final WriteBatch batch = _db.batch();
    batch.delete(qRef);
    batch.update(packRef, <String, dynamic>{
      'questionCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  EditorPack _packFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    return EditorPack(
      id: doc.id,
      title: data['title'] as String? ?? '',
      topic: data['topic'] as String? ?? '',
      questionCount: (data['questionCount'] as num?)?.toInt() ?? 0,
    );
  }

  EditorQuestion _questionFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final List<dynamic> raw = data['options'] as List<dynamic>? ?? <dynamic>[];
    return EditorQuestion(
      id: doc.id,
      text: data['text'] as String? ?? '',
      options: raw.map((dynamic e) => e.toString()).toList(),
      correctIndex: (data['correctIndex'] as num?)?.toInt() ?? 0,
    );
  }
}
