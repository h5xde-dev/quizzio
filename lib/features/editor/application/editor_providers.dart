import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firestore_editor_repository.dart';
import '../domain/editor_models.dart';

final firestoreEditorRepositoryProvider = Provider<FirestoreEditorRepository>((Ref ref) {
  return FirestoreEditorRepository();
});

final editorPacksStreamProvider = StreamProvider<List<EditorPack>>((Ref ref) {
  return ref.watch(firestoreEditorRepositoryProvider).watchPacks();
});

final editorPackStreamProvider =
    StreamProvider.family<EditorPack?, String>((Ref ref, String packId) {
  return ref.watch(firestoreEditorRepositoryProvider).watchPack(packId);
});

final editorQuestionsStreamProvider =
    StreamProvider.family<List<EditorQuestion>, String>((Ref ref, String packId) {
  return ref.watch(firestoreEditorRepositoryProvider).watchQuestions(packId);
});
