import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quizzzio/app/app.dart';

void main() {
  testWidgets('home screen renders mode selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: QuizzzioApp()));

    await tester.pump();
    expect(find.text('Выбери режим'), findsOneWidget);
    expect(find.text('Hotseat'), findsOneWidget);
    expect(find.text('Duel Online'), findsOneWidget);
    expect(find.text('Editor'), findsOneWidget);
  });
}
