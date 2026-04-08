import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class QuizzzioApp extends StatelessWidget {
  const QuizzzioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Quizzzio',
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
