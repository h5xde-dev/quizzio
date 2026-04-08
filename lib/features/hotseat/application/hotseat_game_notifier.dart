import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_hotseat_data.dart';
import '../domain/hotseat_models.dart';

final hotseatGameProvider =
    NotifierProvider<HotseatGameNotifier, HotseatState>(HotseatGameNotifier.new);

class HotseatGameNotifier extends Notifier<HotseatState> {
  @override
  HotseatState build() => const HotseatState();

  static int _chargesEarned(int oldScore, int newScore) {
    if (newScore <= oldScore) {
      return 0;
    }
    return (newScore ~/ 3) - (oldScore ~/ 3);
  }

  void addPlayerNamed(String rawName) {
    final String name = rawName.trim();
    if (name.isEmpty) {
      return;
    }
    state = state.copyWith(
      playerNames: <String>[...state.playerNames, name],
    );
  }

  void removePlayerAt(int index) {
    if (index < 0 || index >= state.playerNames.length) {
      return;
    }
    final List<String> next = List<String>.from(state.playerNames)..removeAt(index);
    state = state.copyWith(playerNames: next);
  }

  void goToPackSelect() {
    if (state.playerNames.length < 2) {
      return;
    }
    state = state.copyWith(phase: HotseatPhase.packSelect);
  }

  void selectPack(HotseatPack pack) {
    state = state.copyWith(
      phase: HotseatPhase.playing,
      selectedPack: pack,
      questionIndex: 0,
      scores: List<int>.filled(state.playerNames.length, 0),
      sabotageCharges: List<int>.filled(state.playerNames.length, 0),
      revealCorrect: false,
      lastCorrect: false,
      clearPendingSabotage: true,
    );
  }

  void answer(int optionIndex) {
    if (state.phase != HotseatPhase.playing || state.revealCorrect) {
      return;
    }
    if (state.pendingSabotage != null) {
      return;
    }
    final HotseatQuestion? q = state.currentQuestion;
    if (q == null) {
      return;
    }
    final bool correct = optionIndex == q.correctIndex;
    final int player = state.activePlayerIndex;
    final List<int> nextScores = List<int>.from(state.scores);
    final List<int> nextCharges = List<int>.from(state.sabotageCharges);
    final int oldScore = nextScores[player];
    if (correct) {
      nextScores[player] = nextScores[player] + 1;
      final int earned = _chargesEarned(oldScore, nextScores[player]);
      if (earned > 0) {
        nextCharges[player] = nextCharges[player] + earned;
      }
    }
    state = state.copyWith(
      scores: nextScores,
      sabotageCharges: nextCharges,
      revealCorrect: true,
      lastCorrect: correct,
    );
  }

  /// Игрок [fromPlayerIndex] (не в кресле) тратит заряд и подставляет активному.
  void playSabotage({
    required int fromPlayerIndex,
    required HotseatSabotageType type,
  }) {
    if (state.phase != HotseatPhase.playing || state.revealCorrect) {
      return;
    }
    if (state.pendingSabotage != null) {
      return;
    }
    if (fromPlayerIndex < 0 || fromPlayerIndex >= state.playerNames.length) {
      return;
    }
    if (fromPlayerIndex == state.activePlayerIndex) {
      return;
    }
    if (state.sabotageCharges[fromPlayerIndex] <= 0) {
      return;
    }
    final List<int> next = List<int>.from(state.sabotageCharges);
    next[fromPlayerIndex] = next[fromPlayerIndex] - 1;
    state = state.copyWith(
      pendingSabotage: type,
      sabotageFromPlayerIndex: fromPlayerIndex,
      sabotageCharges: next,
    );
  }

  void completeSabotage() {
    if (state.pendingSabotage == null) {
      return;
    }
    state = state.copyWith(clearPendingSabotage: true);
  }

  void nextQuestion() {
    final HotseatPack? pack = state.selectedPack;
    if (pack == null) {
      return;
    }
    final int nextIndex = state.questionIndex + 1;
    if (nextIndex >= pack.questions.length) {
      state = state.copyWith(
        phase: HotseatPhase.finished,
        revealCorrect: false,
        clearPendingSabotage: true,
      );
      return;
    }
    state = state.copyWith(
      questionIndex: nextIndex,
      revealCorrect: false,
      lastCorrect: false,
      clearPendingSabotage: true,
    );
  }

  void restartToSetup() {
    state = const HotseatState();
  }

  List<HotseatPack> availablePacks() => sampleHotseatPacks;
}
