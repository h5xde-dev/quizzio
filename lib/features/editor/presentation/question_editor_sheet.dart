import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/editor_providers.dart';
import '../domain/editor_models.dart';

class QuestionEditorSheet extends ConsumerStatefulWidget {
  const QuestionEditorSheet({
    super.key,
    required this.packId,
    this.existing,
  });

  final String packId;
  final EditorQuestion? existing;

  @override
  ConsumerState<QuestionEditorSheet> createState() => _QuestionEditorSheetState();
}

class _QuestionEditorSheetState extends ConsumerState<QuestionEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _textCtrl;
  late final List<TextEditingController> _optionCtrls;

  int _correctIndex = 0;

  @override
  void initState() {
    super.initState();
    final EditorQuestion? e = widget.existing;
    _textCtrl = TextEditingController(text: e?.text ?? '');
    final int nOpt = e?.options.length ?? 0;
    _optionCtrls = List<TextEditingController>.generate(
      4,
      (int i) => TextEditingController(
        text: (e != null && i < nOpt) ? e.options[i] : '',
      ),
    );
    if (e == null) {
      _correctIndex = 0;
    } else {
      final int maxIdx = math.max(0, e.options.length - 1);
      _correctIndex = e.correctIndex.clamp(0, maxIdx);
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    for (final TextEditingController c in _optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _onOptionChanged() {
    final int filled = _nonEmptyFieldIndices().length;
    setState(() {
      if (filled > 0 && _correctIndex >= filled) {
        _correctIndex = filled - 1;
      }
    });
  }

  List<int> _nonEmptyFieldIndices() {
    final List<int> idx = <int>[];
    for (int i = 0; i < _optionCtrls.length; i++) {
      if (_optionCtrls[i].text.trim().isNotEmpty) {
        idx.add(i);
      }
    }
    return idx;
  }

  List<String> _compactOptions() {
    return _nonEmptyFieldIndices()
        .map((int i) => _optionCtrls[i].text.trim())
        .toList();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final List<String> compactOpts = _compactOptions();
    if (compactOpts.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполни как минимум два варианта ответа')),
      );
      return;
    }
    final int correct =
        _correctIndex.clamp(0, compactOpts.length - 1);

    try {
      final repo = ref.read(firestoreEditorRepositoryProvider);
      if (widget.existing == null) {
        await repo.addQuestion(
          packId: widget.packId,
          text: _textCtrl.text,
          options: compactOpts,
          correctIndex: correct,
        );
      } else {
        await repo.updateQuestion(
          packId: widget.packId,
          questionId: widget.existing!.id,
          text: _textCtrl.text,
          options: compactOpts,
          correctIndex: correct,
        );
      }
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<int> fields = _nonEmptyFieldIndices();
    final int filledCount = fields.length;
    final String title =
        widget.existing == null ? 'Новый вопрос' : 'Редактирование';

    return Material(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _textCtrl,
                decoration: const InputDecoration(
                  labelText: 'Текст вопроса',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 5,
                validator: (String? v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Введите формулировку';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Варианты (минимум два непустых)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...List<Widget>.generate(4, (int i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextFormField(
                    controller: _optionCtrls[i],
                    decoration: InputDecoration(
                      labelText: 'Вариант ${String.fromCharCode(65 + i)}',
                      border: const OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => _onOptionChanged(),
                  ),
                );
              }),
              const SizedBox(height: 8),
              if (filledCount >= 2) ...<Widget>[
                Text(
                  'Верный ответ',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(filledCount, (int k) {
                    final int field = fields[k];
                    return ChoiceChip(
                      label: Text(String.fromCharCode(65 + field)),
                      selected: _correctIndex == k,
                      onSelected: (_) => setState(() => _correctIndex = k),
                    );
                  }),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: Text(widget.existing == null ? 'Добавить' : 'Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
