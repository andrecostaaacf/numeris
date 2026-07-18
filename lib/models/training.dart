enum MathOperation { addition, subtraction, multiplication, division }

extension MathOperationText on MathOperation {
  String get symbol => switch (this) {
    MathOperation.addition => '+',
    MathOperation.subtraction => '−',
    MathOperation.multiplication => '×',
    MathOperation.division => '÷',
  };

  String get label => switch (this) {
    MathOperation.addition => 'Addition',
    MathOperation.subtraction => 'Subtraction',
    MathOperation.multiplication => 'Multiplication',
    MathOperation.division => 'Division',
  };
}

class TrainingConfig {
  const TrainingConfig({
    required this.title,
    required this.operations,
    this.difficulty = 1,
    this.questionCount = 20,
    this.seconds,
    this.table,
  });

  final String title;
  final Set<MathOperation> operations;
  final int difficulty;
  final int questionCount;
  final int? seconds;
  final int? table;

  TrainingConfig copyWith({
    String? title,
    Set<MathOperation>? operations,
    int? difficulty,
    int? questionCount,
    int? seconds,
    int? table,
  }) => TrainingConfig(
    title: title ?? this.title,
    operations: operations ?? this.operations,
    difficulty: difficulty ?? this.difficulty,
    questionCount: questionCount ?? this.questionCount,
    seconds: seconds ?? this.seconds,
    table: table ?? this.table,
  );
}

class MathQuestion {
  const MathQuestion({
    required this.left,
    required this.right,
    required this.operation,
    required this.answer,
  });

  final int left;
  final int right;
  final MathOperation operation;
  final int answer;

  String get prompt => '$left ${operation.symbol} $right';

  Map<String, Object> toJson() => {
    'left': left,
    'right': right,
    'operation': operation.name,
    'answer': answer,
  };

  factory MathQuestion.fromJson(Map<String, dynamic> json) => MathQuestion(
    left: json['left'] as int,
    right: json['right'] as int,
    operation: MathOperation.values.byName(json['operation'] as String),
    answer: json['answer'] as int,
  );
}

class SessionResult {
  const SessionResult({
    required this.correct,
    required this.total,
    required this.seconds,
  });

  final int correct;
  final int total;
  final int seconds;

  int get accuracy => total == 0 ? 0 : (correct * 100 / total).round();
}
