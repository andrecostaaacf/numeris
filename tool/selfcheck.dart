// ignore_for_file: avoid_print

import 'dart:math';

import '../lib/core/question_engine.dart';
import '../lib/models/training.dart';

void main() {
  final engine = QuestionEngine(random: Random(42));
  for (final operation in MathOperation.values) {
    final config = TrainingConfig(
      title: operation.label,
      operations: {operation},
      difficulty: 3,
      questionCount: 500,
    );
    for (var index = 0; index < 500; index++) {
      final question = engine.next(config);
      final expected = switch (operation) {
        MathOperation.addition => question.left + question.right,
        MathOperation.subtraction => question.left - question.right,
        MathOperation.multiplication => question.left * question.right,
        MathOperation.division => question.left ~/ question.right,
      };
      if (question.answer != expected) {
        throw StateError('Invalid generated question: ${question.prompt}');
      }
      if (operation == MathOperation.division &&
          question.left % question.right != 0) {
        throw StateError('Non-integral division: ${question.prompt}');
      }
    }
  }
  print('Question engine self-check passed (2,000 generated questions).');
}
