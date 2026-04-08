import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/quiz_mode_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverToBoxAdapter(
            child: _HomeHero(),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                <Widget>[
                  Text(
                    'Выбери режим',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.outline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  QuizModeCard(
                    title: 'Hotseat',
                    subtitle: 'Один экран, игроки по очереди',
                    icon: Icons.groups_rounded,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[AppColors.teal, AppColors.tealDark],
                    ),
                    onTap: () => context.go('/hotseat'),
                  ),
                  const SizedBox(height: 12),
                  QuizModeCard(
                    title: 'Duel Online',
                    subtitle: 'Матчмейкинг и дуэли в реальном времени',
                    icon: Icons.bolt_rounded,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[AppColors.coral, Color(0xFFEA580C)],
                    ),
                    onTap: () => context.go('/duel'),
                  ),
                  const SizedBox(height: 12),
                  QuizModeCard(
                    title: 'Редактор',
                    subtitle: 'Паки вопросов и темы',
                    icon: Icons.auto_fix_high_rounded,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        AppColors.gold,
                        AppColors.gold.withValues(alpha: 0.75),
                      ],
                    ),
                    onTap: () => context.go('/editor'),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'Quizzzio',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.outline.withValues(alpha: 0.7),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.tealDark,
            AppColors.night,
            Color(0xFF0F172A),
          ],
          stops: <double>[0, 0.55, 1],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x400F766E),
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -40,
            top: -30,
            child: _GlowBlob(
              color: Colors.white.withValues(alpha: 0.07),
              size: 180,
            ),
          ),
          Positioned(
            left: -50,
            bottom: 20,
            child: _GlowBlob(
              color: AppColors.coralSoft.withValues(alpha: 0.12),
              size: 160,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Quizzzio',
                    style: GoogleFonts.fraunces(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Собери друзей и проверь, кто умнее — '
                    'локально или в онлайн-дуэли.',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      height: 1.45,
                      color: Colors.white.withValues(alpha: 0.88),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
