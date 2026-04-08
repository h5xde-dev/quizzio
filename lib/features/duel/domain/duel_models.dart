enum DuelSabotageType { freezeKeyboard, hideChoices, reverseControls }

class DuelQuestion {
  const DuelQuestion({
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

class QuestionPack {
  const QuestionPack({
    required this.id,
    required this.title,
    required this.topic,
    required this.questionCount,
  });

  final String id;
  final String title;
  final String topic;
  final int questionCount;
}

class DuelSession {
  const DuelSession({
    required this.id,
    required this.playerA,
    required this.playerB,
    required this.packId,
    required this.startedAtEpochMs,
  });

  final String id;
  final String playerA;
  final String playerB;
  final String packId;
  final int startedAtEpochMs;
}

class SabotageAction {
  const SabotageAction({
    required this.fromUserId,
    required this.toUserId,
    required this.type,
    required this.durationMs,
  });

  final String fromUserId;
  final String toUserId;
  final DuelSabotageType type;
  final int durationMs;
}
