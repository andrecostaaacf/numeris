import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/training.dart';
import 'training_screen.dart';

class TrainingSetupScreen extends StatefulWidget {
  const TrainingSetupScreen({
    super.key,
    required this.state,
    this.tablesOnly = false,
  });

  final AppState state;
  final bool tablesOnly;

  @override
  State<TrainingSetupScreen> createState() => _TrainingSetupScreenState();
}

class _TrainingSetupScreenState extends State<TrainingSetupScreen> {
  final Set<MathOperation> _operations = {
    MathOperation.addition,
    MathOperation.subtraction,
  };
  int _difficulty = 1;
  int _count = 20;
  int _table = 7;

  @override
  void initState() {
    super.initState();
    if (widget.tablesOnly) {
      _operations
        ..clear()
        ..add(MathOperation.multiplication);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.tablesOnly ? 'Math tables' : 'Personal training'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          widget.tablesOnly ? 'Pick a table' : 'Build your workout',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          widget.tablesOnly
              ? 'Practise one family at a time.'
              : 'Choose exactly what you want to improve.',
        ),
        const SizedBox(height: 28),
        if (widget.tablesOnly) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(12, (index) {
              final value = index + 1;
              return ChoiceChip(
                label: Text('$value'),
                selected: _table == value,
                onSelected: (_) => setState(() => _table = value),
              );
            }),
          ),
        ] else ...[
          const _Label('Operations'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MathOperation.values
                .map(
                  (operation) => FilterChip(
                    avatar: Text(
                      operation.symbol,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    label: Text(operation.label),
                    selected: _operations.contains(operation),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _operations.add(operation);
                      } else if (_operations.length > 1) {
                        _operations.remove(operation);
                      }
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 28),
          const _Label('Difficulty'),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('Easy')),
              ButtonSegment(value: 2, label: Text('Medium')),
              ButtonSegment(value: 3, label: Text('Hard')),
            ],
            selected: {_difficulty},
            onSelectionChanged: (value) =>
                setState(() => _difficulty = value.first),
          ),
        ],
        const SizedBox(height: 28),
        const _Label('Questions'),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 10, label: Text('10')),
            ButtonSegment(value: 20, label: Text('20')),
            ButtonSegment(value: 40, label: Text('40')),
          ],
          selected: {_count},
          onSelectionChanged: (value) => setState(() => _count = value.first),
        ),
        const SizedBox(height: 36),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: _start,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start workout'),
        ),
      ],
    ),
  );

  void _start() {
    final config = TrainingConfig(
      title: widget.tablesOnly ? 'Table of $_table' : 'Personal training',
      operations: Set.of(_operations),
      difficulty: _difficulty,
      questionCount: _count,
      table: widget.tablesOnly ? _table : null,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TrainingScreen(state: widget.state, config: config),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
