import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../application/hotseat_game_notifier.dart';
import '../domain/hotseat_models.dart';
import 'hotseat_game_template.dart';

class HotseatScreen extends ConsumerStatefulWidget {
  const HotseatScreen({super.key});

  @override
  ConsumerState<HotseatScreen> createState() => _HotseatScreenState();
}

class _HotseatScreenState extends ConsumerState<HotseatScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HotseatState state = ref.watch(hotseatGameProvider);
    final HotseatGameNotifier game = ref.read(hotseatGameProvider.notifier);

    final bool inGame = state.phase == HotseatPhase.playing;
    return Scaffold(
      backgroundColor: inGame ? AppColors.cream : null,
      appBar: AppBar(
        title: Text(inGame ? 'Игра' : 'Hotseat'),
        surfaceTintColor: inGame ? Colors.transparent : null,
        actions: <Widget>[
          if (state.phase != HotseatPhase.playerSetup)
            TextButton(
              onPressed: () {
                game.restartToSetup();
                _nameController.clear();
              },
              child: const Text('Сброс'),
            ),
        ],
      ),
      body: switch (state.phase) {
        HotseatPhase.playerSetup => _PlayerSetupBody(
            playerNames: state.playerNames,
            nameController: _nameController,
            onAdd: () {
              game.addPlayerNamed(_nameController.text);
              _nameController.clear();
            },
            onRemove: game.removePlayerAt,
            onContinue: state.playerNames.length >= 2 ? game.goToPackSelect : null,
          ),
        HotseatPhase.packSelect => _PackSelectBody(
            packs: game.availablePacks(),
            onSelect: game.selectPack,
          ),
        HotseatPhase.playing => HotseatPlayingTemplate(
            state: state,
            onAnswer: game.answer,
            onNext: game.nextQuestion,
            onPlaySabotage: game.playSabotage,
            onCompleteSabotage: game.completeSabotage,
          ),
        HotseatPhase.finished => _FinishedBody(
            playerNames: state.playerNames,
            scores: state.scores,
            onAgain: () {
              game.restartToSetup();
              _nameController.clear();
            },
          ),
      },
    );
  }
}

class _PlayerSetupBody extends StatelessWidget {
  const _PlayerSetupBody({
    required this.playerNames,
    required this.nameController,
    required this.onAdd,
    required this.onRemove,
    required this.onContinue,
  });

  final List<String> playerNames;
  final TextEditingController nameController;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Добавьте от двух игроков — устройство передаётся по очереди.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: nameController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Имя игрока',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => onAdd(),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onAdd,
              child: const Text('Добавить'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (playerNames.isEmpty)
          Text(
            'Список пуст',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          )
        else
          ...List<Widget>.generate(playerNames.length, (int i) {
            return Card(
              child: ListTile(
                title: Text(playerNames[i]),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => onRemove(i),
                  tooltip: 'Убрать',
                ),
              ),
            );
          }),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onContinue,
            child: const Text('Выбрать пак'),
          ),
        ),
        if (playerNames.length < 2)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Нужно минимум два игрока.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
      ],
    );
  }
}

class _PackSelectBody extends StatelessWidget {
  const _PackSelectBody({
    required this.packs,
    required this.onSelect,
  });

  final List<HotseatPack> packs;
  final void Function(HotseatPack pack) onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: packs.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Text(
            'Выберите набор вопросов',
            style: Theme.of(context).textTheme.titleMedium,
          );
        }
        final HotseatPack pack = packs[index - 1];
        return Card(
          child: ListTile(
            title: Text(pack.title),
            subtitle: Text('${pack.topic} · ${pack.questions.length} вопросов'),
            trailing: const Icon(Icons.play_arrow),
            onTap: () => onSelect(pack),
          ),
        );
      },
    );
  }
}

class _FinishedBody extends StatelessWidget {
  const _FinishedBody({
    required this.playerNames,
    required this.scores,
    required this.onAgain,
  });

  final List<String> playerNames;
  final List<int> scores;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<int> order = List<int>.generate(playerNames.length, (int i) => i);
    order.sort((int a, int b) => scores[b].compareTo(scores[a]));

    return ColoredBox(
      color: AppColors.cream,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[AppColors.tealDark, AppColors.teal],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Игра окончена',
                  style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Счёт и места',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: <Widget>[
                ...List<Widget>.generate(order.length, (int rank) {
                  final int i = order[rank];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      color: theme.colorScheme.surface,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            '${rank + 1}',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        title: Text(playerNames[i]),
                        trailing: Text(
                          '${scores[i]} очков',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: onAgain,
                    child: const Text('Играть снова'),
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
