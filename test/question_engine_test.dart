import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/core/question_engine.dart';
import 'package:numeris/models/training.dart';

void main() {
  test('generated division questions always have whole-number answers', () {
    final engine = QuestionEngine(random: Random(42));
    const config = TrainingConfig(
      title: 'Division',
      operations: {MathOperation.division},
      difficulty: 3,
      questionCount: 100,
    );

    for (var index = 0; index < 100; index++) {
      final question = engine.next(config);
      expect(question.left ~/ question.right, question.answer);
      expect(question.left % question.right, 0);
    }
  });

  test('easy subtraction does not generate negative answers', () {
    final engine = QuestionEngine(random: Random(7));
    const config = TrainingConfig(
      title: 'Subtraction',
      operations: {MathOperation.subtraction},
      questionCount: 100,
    );

    for (var index = 0; index < 100; index++) {
      expect(engine.next(config).answer, greaterThanOrEqualTo(0));
    }
  });
}
