import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import '../domain/duel_models.dart';

abstract interface class DuelRepository {
  Stream<List<QuestionPack>> watchPacks();
  Stream<DuelSession?> watchSession(String sessionId);
  Future<void> sendSabotage(String sessionId, SabotageAction action);
  Future<List<DuelQuestion>> fetchQuestionsForPack(String packId);
}

class FirebaseDuelRepository implements DuelRepository {
  FirebaseDuelRepository({
    FirebaseFirestore? firestore,
    FirebaseDatabase? realtimeDb,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _realtimeDb = realtimeDb ?? FirebaseDatabase.instance;

  final FirebaseFirestore _firestore;
  final FirebaseDatabase _realtimeDb;

  @override
  Stream<List<QuestionPack>> watchPacks() {
    return _firestore.collection('question_packs').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return QuestionPack(
          id: doc.id,
          title: data['title'] as String? ?? 'Без названия',
          topic: data['topic'] as String? ?? 'Общее',
          questionCount: data['questionCount'] as int? ?? 0,
        );
      }).toList();
    });
  }

  @override
  Stream<DuelSession?> watchSession(String sessionId) {
    final ref = _realtimeDb.ref('duel_sessions/$sessionId');
    return ref.onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map<Object?, Object?>) {
        return null;
      }
      return DuelSession(
        id: sessionId,
        playerA: value['playerA'] as String? ?? '',
        playerB: value['playerB'] as String? ?? '',
        packId: value['packId'] as String? ?? '',
        startedAtEpochMs: value['startedAtEpochMs'] as int? ?? 0,
      );
    });
  }

  @override
  Future<List<DuelQuestion>> fetchQuestionsForPack(String packId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('question_packs')
        .doc(packId)
        .collection('questions')
        .orderBy(FieldPath.documentId)
        .get();

    return snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
      final Map<String, dynamic> data = doc.data();
      final List<dynamic> raw = data['options'] as List<dynamic>? ?? <dynamic>[];
      return DuelQuestion(
        id: doc.id,
        text: data['text'] as String? ?? '',
        options: raw.map((dynamic e) => e.toString()).toList(),
        correctIndex: (data['correctIndex'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  @override
  Future<void> sendSabotage(String sessionId, SabotageAction action) async {
    final ref = _realtimeDb.ref('duel_sessions/$sessionId/sabotage').push();
    await ref.set(<String, Object>{
      'fromUserId': action.fromUserId,
      'toUserId': action.toUserId,
      'type': action.type.name,
      'durationMs': action.durationMs,
      'sentAt': ServerValue.timestamp,
    });
  }
}
