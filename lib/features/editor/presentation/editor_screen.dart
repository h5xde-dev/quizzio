import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/editor_providers.dart';
import '../data/firestore_editor_repository.dart';
import '../domain/editor_models.dart';

class EditorScreen extends ConsumerWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<EditorPack>> packsAsync =
        ref.watch(editorPacksStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Редактор паков')),
      body: packsAsync.when(
        data: (List<EditorPack> packs) {
          if (packs.isEmpty) {
            return Center(
              child: Text(
                'Пока нет паков. Создай первый набор вопросов.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: packs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final EditorPack pack = packs[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.quiz_outlined),
                  title: Text(pack.title.isEmpty ? 'Без названия' : pack.title),
                  subtitle: Text(
                    '${pack.topic.isEmpty ? 'Без темы' : pack.topic} · '
                    '${pack.questionCount} ${_pluralQuestions(pack.questionCount)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Удалить пак',
                    onPressed: () => _confirmDeletePack(context, ref, pack),
                  ),
                  onTap: () => context.push('/editor/pack/${pack.id}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Не удалось загрузить паки. Проверь Firebase и правила Firestore.\n\n$err',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePackDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Новый пак'),
      ),
    );
  }

  static String _pluralQuestions(int n) {
    final int m = n % 100;
    final int m10 = n % 10;
    if (m >= 11 && m <= 14) {
      return 'вопросов';
    }
    if (m10 == 1) {
      return 'вопрос';
    }
    if (m10 >= 2 && m10 <= 4) {
      return 'вопроса';
    }
    return 'вопросов';
  }
}

Future<void> _showCreatePackDialog(BuildContext context, WidgetRef ref) async {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController topicCtrl = TextEditingController();

  final bool? created = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        title: const Text('Новый пак'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (String? v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Введите название';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: topicCtrl,
                decoration: const InputDecoration(
                  labelText: 'Тема',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (String? v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Укажите тему';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Создать'),
          ),
        ],
      );
    },
  );

  if (created == true && context.mounted) {
    try {
      final FirestoreEditorRepository repo =
          ref.read(firestoreEditorRepositoryProvider);
      final String id = await repo.createPack(
        title: titleCtrl.text,
        topic: topicCtrl.text,
      );
      if (context.mounted) {
        context.push('/editor/pack/$id');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка создания: $e')),
        );
      }
    }
  }

  titleCtrl.dispose();
  topicCtrl.dispose();
}

Future<void> _confirmDeletePack(
  BuildContext context,
  WidgetRef ref,
  EditorPack pack,
) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        title: const Text('Удалить пак?'),
        content: Text(
          '«${pack.title.isEmpty ? pack.id : pack.title}» и все вопросы '
          'будут удалены безвозвратно.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      );
    },
  );

  if (ok != true || !context.mounted) {
    return;
  }

  try {
    await ref.read(firestoreEditorRepositoryProvider).deletePack(pack.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пак удалён')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось удалить: $e')),
      );
    }
  }
}
