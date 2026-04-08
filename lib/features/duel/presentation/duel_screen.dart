import 'package:flutter/material.dart';

class DuelScreen extends StatelessWidget {
  const DuelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Duel Online')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          _InfoCard(
            title: 'Матчмейкинг',
            text: 'Поиск соперника по рейтингу и выбранному паку вопросов.',
          ),
          SizedBox(height: 12),
          _InfoCard(
            title: 'Напакостить',
            text: 'Пример эффекта: заморозка ввода соперника на 3 секунды.',
          ),
          SizedBox(height: 12),
          _InfoCard(
            title: 'Реалтайм',
            text: 'События дуэли и эффекты синхронизируются через Realtime DB.',
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(text),
          ],
        ),
      ),
    );
  }
}
