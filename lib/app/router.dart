import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/duel/presentation/duel_screen.dart';
import '../features/editor/presentation/editor_screen.dart';
import '../features/editor/presentation/pack_editor_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/hotseat/presentation/hotseat_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'hotseat',
          builder: (BuildContext context, GoRouterState state) {
            return const HotseatScreen();
          },
        ),
        GoRoute(
          path: 'duel',
          builder: (BuildContext context, GoRouterState state) {
            return const DuelScreen();
          },
        ),
        GoRoute(
          path: 'editor',
          builder: (BuildContext context, GoRouterState state) {
            return const EditorScreen();
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'pack/:packId',
              builder: (BuildContext context, GoRouterState state) {
                final String packId = state.pathParameters['packId']!;
                return PackEditorScreen(packId: packId);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
