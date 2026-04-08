import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/editor_providers.dart';
import '../domain/editor_models.dart';
import 'question_editor_sheet.dart';

class PackEditorScreen extends ConsumerStatefulWidget {
  const PackEditorScreen({super.key, required this.packId});

  final String packId;

  @override
  ConsumerState<PackEditorScreen> createState() => _PackEditorScreenState();
}

class _PackEditorScreenState extends ConsumerState<PackEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _topicCtrl;
  String _lastLoadedPackId = '';
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _topicCtrl = TextEditingController();
    _titleCtrl.addListener(_onFieldChanged);
    _topicCtrl.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (!_dirty) {
      setState(() => _dirty = true);
    }
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_onFieldChanged);
    _topicCtrl.removeListener(_onFieldChanged);
    _titleCtrl.dispose();
    _topicCtrl.dispose();
    super.dispose();
  }

  void _syncFromPack(EditorPack pack) {
    if (_lastLoadedPackId != pack.id) {
      _lastLoadedPackId = pack.id;
      _titleCtrl.text = pack.title;
      _topicCtrl.text = pack.topic;
      _dirty = false;
      return;
    }
    if (!_dirty) {
      _titleCtrl.text = pack.title;
      _topicCtrl.text = pack.topic;
    }
  }

  Future<void> _saveMeta() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    try {
      await ref.read(firestoreEditorRepositoryProvider).updatePack(
            packId: widget.packId,
            title: _titleCtrl.text,
            topic: _topicCtrl.text,
          );
      if (mounted) {
        setState(() => _dirty = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Сохранено')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка сохранения: $e')),
        );
      }
    }
  }

  Future<void> _openQuestionEditor([EditorQuestion? existing]) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: QuestionEditorSheet(
            packId: widget.packId,
            existing: existing,
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteQuestion(EditorQuestion q) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Удалить вопрос?'),
          content: Text(
            q.text.length > 120 ? '${q.text.substring(0, 120)}…' : q.text,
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

    if (ok != true || !mounted) {
      return;
    }

    try {
      await ref.read(firestoreEditorRepositoryProvider).deleteQuestion(
            packId: widget.packId,
            questionId: q.id,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Вопрос удалён')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось удалить: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EditorPack?> packAsync =
        ref.watch(editorPackStreamProvider(widget.packId));
    final AsyncValue<List<EditorQuestion>> questionsAsync =
        ref.watch(editorQuestionsStreamProvider(widget.packId));

    return Scaffold(
      appBar: AppBar(
        title: packAsync.when(
          data: (EditorPack? p) => Text(p?.title.isNotEmpty == true ? p!.title : 'Пак'),
          loading: () => const Text('Пак'),
          error: (_, _) => const Text('Пак'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _saveMeta,
            child: const Text('Сохранить'),
          ),
        ],
      ),
      body: packAsync.when(
        data: (EditorPack? pack) {
          if (pack == null) {
            return const Center(child: Text('Пак не найден'));
          }
          _syncFromPack(pack);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Название пака',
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
                      controller: _topicCtrl,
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
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Text(
                    'Вопросы',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    '${pack.questionCount}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              questionsAsync.when(
                data: (List<EditorQuestion> list) {
                  if (list.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Добавь первый вопрос — четыре варианта и один верный.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: List<Widget>.generate(list.length, (int i) {
                      final EditorQuestion q = list[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${i + 1}')),
                          title: Text(
                            q.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text('${q.options.length} варианта'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                tooltip: 'Изменить',
                                onPressed: () => _openQuestionEditor(q),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Удалить',
                                onPressed: () => _confirmDeleteQuestion(q),
                              ),
                            ],
                          ),
                          onTap: () => _openQuestionEditor(q),
                        ),
                      );
                    }),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (Object e, StackTrace _) => Text('Вопросы: $e'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace _) => Center(child: Text('Ошибка: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openQuestionEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Вопрос'),
      ),
    );
  }
}
