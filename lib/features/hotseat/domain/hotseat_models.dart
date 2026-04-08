enum HotseatPhase { playerSetup, packSelect, playing, finished }

/// Подстава для игрока в горячем кресле.
enum HotseatSabotageType {
  /// Пятна, которые нужно «стереть» тапами.
  grime,

  /// Варианты в «льду», нужно тапать чтобы отогреть.
  freeze,

  /// Варианты «упали», нужно трясти устройство.
  shake,
}

final class HotseatQuestion {
  const HotseatQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final String text;
  final List<String> options;
  final int correctIndex;
}

final class HotseatPack {
  const HotseatPack({
    required this.id,
    required this.title,
    required this.topic,
    required this.questions,
  });

  final String id;
  final String title;
  final String topic;
  final List<HotseatQuestion> questions;
}

final class HotseatState {
  const HotseatState({
    this.phase = HotseatPhase.playerSetup,
    this.playerNames = const <String>[],
    this.selectedPack,
    this.questionIndex = 0,
    this.scores = const <int>[],
    this.revealCorrect = false,
    this.lastCorrect = false,
    this.sabotageCharges = const <int>[],
    this.pendingSabotage,
    this.sabotageFromPlayerIndex,
  });

  final HotseatPhase phase;
  final List<String> playerNames;
  final HotseatPack? selectedPack;
  final int questionIndex;
  final List<int> scores;
  final bool revealCorrect;
  final bool lastCorrect;

  /// Сколько «подстав» можно сыграть (начисляется за каждые 3 очка).
  final List<int> sabotageCharges;

  /// Активный игрок должен пройти мини-игру перед ответом.
  final HotseatSabotageType? pendingSabotage;

  /// Кто запустил текущую подставу (для подсказок в UI).
  final int? sabotageFromPlayerIndex;

  int get activePlayerIndex {
    final int count = playerNames.length;
    if (count == 0) {
      return 0;
    }
    return questionIndex % count;
  }

  HotseatQuestion? get currentQuestion {
    final HotseatPack? pack = selectedPack;
    if (pack == null || questionIndex >= pack.questions.length) {
      return null;
    }
    return pack.questions[questionIndex];
  }

  HotseatState copyWith({
    HotseatPhase? phase,
    List<String>? playerNames,
    HotseatPack? selectedPack,
    int? questionIndex,
    List<int>? scores,
    bool? revealCorrect,
    bool? lastCorrect,
    List<int>? sabotageCharges,
    HotseatSabotageType? pendingSabotage,
    int? sabotageFromPlayerIndex,
    bool clearPendingSabotage = false,
  }) {
    return HotseatState(
      phase: phase ?? this.phase,
      playerNames: playerNames ?? this.playerNames,
      selectedPack: selectedPack ?? this.selectedPack,
      questionIndex: questionIndex ?? this.questionIndex,
      scores: scores ?? this.scores,
      revealCorrect: revealCorrect ?? this.revealCorrect,
      lastCorrect: lastCorrect ?? this.lastCorrect,
      sabotageCharges: sabotageCharges ?? this.sabotageCharges,
      pendingSabotage:
          clearPendingSabotage ? null : (pendingSabotage ?? this.pendingSabotage),
      sabotageFromPlayerIndex: clearPendingSabotage
          ? null
          : (sabotageFromPlayerIndex ?? this.sabotageFromPlayerIndex),
    );
  }
}
