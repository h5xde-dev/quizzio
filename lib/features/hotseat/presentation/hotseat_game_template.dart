import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/hotseat_models.dart';
import 'hotseat_sabotage_hints.dart';
import 'hotseat_sabotage_layers.dart';

/// Оболочка экрана игры: прогресс, карточка вопроса, варианты с буквами, нижний док счёта.
class HotseatPlayingTemplate extends StatelessWidget {
  const HotseatPlayingTemplate({
    super.key,
    required this.state,
    required this.onAnswer,
    required this.onNext,
    required this.onPlaySabotage,
    required this.onCompleteSabotage,
  });

  final HotseatState state;
  final void Function(int optionIndex) onAnswer;
  final VoidCallback onNext;
  final void Function({required int fromPlayerIndex, required HotseatSabotageType type})
      onPlaySabotage;
  final VoidCallback onCompleteSabotage;

  void _answerAfterSabotage(int i) {
    onCompleteSabotage();
    onAnswer(i);
  }

  @override
  Widget build(BuildContext context) {
    final HotseatQuestion? q = state.currentQuestion;
    final HotseatPack? pack = state.selectedPack;
    if (q == null || pack == null) {
      return const Center(child: Text('Нет вопроса'));
    }

    final ThemeData theme = Theme.of(context);
    final int total = pack.questions.length;
    final int n = state.questionIndex + 1;
    final int active = state.activePlayerIndex;
    final String activeName = state.playerNames[active];
    final HotseatSabotageType? sabotage = state.pendingSabotage;
    final int? fromIdx = state.sabotageFromPlayerIndex;
    final String? fromName =
        fromIdx != null ? state.playerNames[fromIdx] : null;
    final double progress = total > 0 ? n / total : 0;

    final Widget core = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            theme.colorScheme.primary.withValues(alpha: 0.12),
            AppColors.cream,
            theme.colorScheme.surface,
          ],
          stops: const <double>[0, 0.35, 1],
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: <Widget>[
                  Text(
                    'Раунд $n / $total',
                    style: theme.textTheme.labelLarge?.copyWith(
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    pack.title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _HotSeatBanner(name: activeName),
                    if (!state.revealCorrect) ...<Widget>[
                      const SizedBox(height: 12),
                      const _SabotageHintsExpansion(),
                    ],
                    if (sabotage != null && fromName != null) ...<Widget>[
                      const SizedBox(height: 12),
                      _SabotageAlertBanner(
                        fromName: fromName,
                        type: sabotage,
                      ),
                    ],
                    const SizedBox(height: 20),
                    _QuestionCard(
                      text: q.text,
                      dimmed: sabotage != null && sabotage != HotseatSabotageType.grime,
                    ),
                    const SizedBox(height: 20),
                    if (!state.revealCorrect && sabotage == null)
                      _SabotageLaunchPanel(
                        state: state,
                        activeIndex: active,
                        onPlay: onPlaySabotage,
                      ),
                    if (!state.revealCorrect) const SizedBox(height: 12),
                    ..._buildOptions(
                      context,
                      q: q,
                      sabotage: sabotage,
                      revealCorrect: state.revealCorrect,
                      onAnswer: onAnswer,
                      onAnswerAfterSabotage: _answerAfterSabotage,
                    ),
                    if (state.revealCorrect) ...<Widget>[
                      const SizedBox(height: 16),
                      _RevealBanner(correct: state.lastCorrect),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: onNext,
                          child: Text(
                            n >= total ? 'К итогам' : 'Следующий вопрос',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _ScoreDock(state: state),
          ],
        ),
      ),
    );

    if (sabotage == HotseatSabotageType.grime) {
      return SabotageGrimeLayer(
        onComplete: onCompleteSabotage,
        child: core,
      );
    }
    return core;
  }

  List<Widget> _buildOptions(
    BuildContext context, {
    required HotseatQuestion q,
    required HotseatSabotageType? sabotage,
    required bool revealCorrect,
    required void Function(int) onAnswer,
    required void Function(int) onAnswerAfterSabotage,
  }) {
    const List<String> letters = <String>['A', 'B', 'C', 'D'];

    if (revealCorrect) {
      return List<Widget>.generate(q.options.length, (int i) {
        final bool isCorrect = i == q.correctIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _LetterOptionTile(
            letter: letters[i],
            label: q.options[i],
            state: isCorrect ? _OptionVisualState.correct : _OptionVisualState.neutral,
            onTap: null,
          ),
        );
      });
    }

    if (sabotage == HotseatSabotageType.freeze) {
      return <Widget>[
        SabotageFreezeOptions(
          optionLabels: q.options,
          onAnswer: onAnswerAfterSabotage,
        ),
      ];
    }
    if (sabotage == HotseatSabotageType.shake) {
      return <Widget>[
        SabotageShakeOptions(
          optionLabels: q.options,
          onAnswer: onAnswerAfterSabotage,
        ),
      ];
    }

    return List<Widget>.generate(q.options.length, (int i) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _LetterOptionTile(
          letter: letters[i],
          label: q.options[i],
          state: _OptionVisualState.normal,
          onTap: () => onAnswer(i),
        ),
      );
    });
  }

}

enum _OptionVisualState { normal, correct, neutral }

class _LetterOptionTile extends StatelessWidget {
  const _LetterOptionTile({
    required this.letter,
    required this.label,
    required this.state,
    this.onTap,
  });

  final String letter;
  final String label;
  final _OptionVisualState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    late Color bg;
    late Color border;
    late Color letterBg;
    late Color letterFg;
    Widget? trailing;

    switch (state) {
      case _OptionVisualState.normal:
        bg = cs.surface;
        border = cs.outlineVariant.withValues(alpha: 0.6);
        letterBg = cs.primaryContainer;
        letterFg = cs.onPrimaryContainer;
        trailing = null;
      case _OptionVisualState.correct:
        bg = cs.primaryContainer.withValues(alpha: 0.65);
        border = cs.primary;
        letterBg = cs.primary;
        letterFg = cs.onPrimary;
        trailing = Icon(Icons.check_circle_rounded, color: cs.primary);
      case _OptionVisualState.neutral:
        bg = cs.surfaceContainerHighest.withValues(alpha: 0.5);
        border = cs.outlineVariant.withValues(alpha: 0.4);
        letterBg = cs.surfaceContainerHigh;
        letterFg = cs.onSurfaceVariant;
        trailing = null;
    }

    return Material(
      color: bg,
      elevation: state == _OptionVisualState.normal ? 0 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: state == _OptionVisualState.normal ? 1 : 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: letterBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  letter,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: letterFg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(height: 1.25),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _HotSeatBanner extends StatelessWidget {
  const _HotSeatBanner({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.tealDark, AppColors.teal],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.whatshot_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'СЕЙЧАС ОТВЕЧАЕТ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SabotageHintsExpansion extends StatelessWidget {
  const _SabotageHintsExpansion();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(16),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          leading: Icon(Icons.lightbulb_outline_rounded, color: theme.colorScheme.primary),
          title: Text(
            HotseatSabotageHints.overviewTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            HotseatSabotageHints.overviewBody,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          children: <Widget>[
            _hintRow(
              context,
              Icons.blur_on_rounded,
              HotseatSabotageHints.attackerLine(HotseatSabotageType.grime),
            ),
            _hintRow(
              context,
              Icons.ac_unit_rounded,
              HotseatSabotageHints.attackerLine(HotseatSabotageType.freeze),
            ),
            _hintRow(
              context,
              Icons.vibration_rounded,
              HotseatSabotageHints.attackerLine(HotseatSabotageType.shake),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _hintRow(BuildContext context, IconData icon, String text) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall?.copyWith(height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _SabotageAlertBanner extends StatelessWidget {
  const _SabotageAlertBanner({
    required this.fromName,
    required this.type,
  });

  final String fromName;
  final HotseatSabotageType type;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.bolt_rounded, color: theme.colorScheme.error),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$fromName подставил: ${HotseatSabotageHints.shortLabel(type)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  HotseatSabotageHints.victimAction(type),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer.withValues(alpha: 0.92),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.text, this.dimmed = false});

  final String text;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AnimatedOpacity(
      opacity: dimmed ? 0.55 : 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          text,
          style: theme.textTheme.titleLarge?.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _RevealBanner extends StatelessWidget {
  const _RevealBanner({required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color bg = correct
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.errorContainer;
    final Color fg = correct
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onErrorContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            correct ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
            color: fg,
            size: 32,
          ),
          const SizedBox(width: 12),
          Text(
            correct ? 'Верно!' : 'Мимо',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreDock extends StatelessWidget {
  const _ScoreDock({required this.state});

  final HotseatState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Material(
      elevation: 8,
      shadowColor: Colors.black26,
      color: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.leaderboard_outlined, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Счёт и подставы',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              HotseatSabotageHints.chargesRule,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List<Widget>.generate(state.playerNames.length, (int i) {
                final int score = state.scores[i];
                final int ch = state.sabotageCharges.length > i ? state.sabotageCharges[i] : 0;
                final bool isActive = i == state.activePlayerIndex;
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  label: Text(
                    '${state.playerNames[i]}  ·  $score оч.  ·  $ch ⚡',
                    style: theme.textTheme.bodySmall,
                  ),
                  side: BorderSide(
                    color: isActive
                        ? theme.colorScheme.primary.withValues(alpha: 0.5)
                        : theme.colorScheme.outlineVariant,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SabotageLaunchPanel extends StatelessWidget {
  const _SabotageLaunchPanel({
    required this.state,
    required this.activeIndex,
    required this.onPlay,
  });

  final HotseatState state;
  final int activeIndex;
  final void Function({required int fromPlayerIndex, required HotseatSabotageType type})
      onPlay;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Widget> rows = <Widget>[];

    for (int i = 0; i < state.playerNames.length; i++) {
      if (i == activeIndex) {
        continue;
      }
      final int ch = state.sabotageCharges.length > i ? state.sabotageCharges[i] : 0;
      if (ch <= 0) {
        continue;
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  '${state.playerNames[i]} · $ch ⚡',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  _MiniSabotageButton(
                    icon: Icons.blur_on_rounded,
                    type: HotseatSabotageType.grime,
                    onTap: () => onPlay(fromPlayerIndex: i, type: HotseatSabotageType.grime),
                  ),
                  _MiniSabotageButton(
                    icon: Icons.ac_unit_rounded,
                    type: HotseatSabotageType.freeze,
                    onTap: () => onPlay(fromPlayerIndex: i, type: HotseatSabotageType.freeze),
                  ),
                  _MiniSabotageButton(
                    icon: Icons.vibration_rounded,
                    type: HotseatSabotageType.shake,
                    onTap: () => onPlay(fromPlayerIndex: i, type: HotseatSabotageType.shake),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

      return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Подстава',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            HotseatSabotageHints.overviewBody,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 6),
          Text(
            'Тапни иконку — эффект получит тот, кто сейчас отвечает.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }
}

class _MiniSabotageButton extends StatelessWidget {
  const _MiniSabotageButton({
    required this.icon,
    required this.type,
    required this.onTap,
  });

  final IconData icon;
  final HotseatSabotageType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${HotseatSabotageHints.tooltip(type)}\n${HotseatSabotageHints.attackerLine(type)}',
      child: IconButton.filledTonal(
        onPressed: onTap,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(10),
        ),
      ),
    );
  }
}
