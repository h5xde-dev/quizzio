final class EditorPack {
  const EditorPack({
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

final class EditorQuestion {
  const EditorQuestion({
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
