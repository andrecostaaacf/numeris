import 'dart:math';

import '../models/training.dart';

class QuestionEngine {
  QuestionEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  MathQuestion next(TrainingConfig config) {
    final operations = config.operations.toList();
    final operation = operations[_random.nextInt(operations.length)];
    final max = switch (config.difficulty) {
      1 => 12,
      2 => 50,
      _ => 200,
    };
    var left = config.table ?? (_random.nextInt(max) + 1);
    var right = _random.nextInt(config.table == null ? max : 12) + 1;

    return switch (operation) {
      MathOperation.addition => MathQuestion(
        left: left,
        right: right,
        operation: operation,
        answer: left + right,
      ),
      MathOperation.subtraction => () {
        if (config.difficulty < 3 && right > left) {
          final swap = left;
          left = right;
          right = swap;
        }
        return MathQuestion(
          left: left,
          right: right,
          operation: operation,
          answer: left - right,
        );
      }(),
      MathOperation.multiplication => MathQuestion(
        left: left,
        right: right,
        operation: operation,
        answer: left * right,
      ),
      MathOperation.division => () {
        final divisor = right;
        final quotient = left;
        return MathQuestion(
          left: divisor * quotient,
          right: divisor,
          operation: operation,
          answer: quotient,
        );
      }(),
    };
  }
}
