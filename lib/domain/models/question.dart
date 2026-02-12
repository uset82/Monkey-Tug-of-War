enum Operation { addition, subtraction, multiplication, division, mixed }

extension OperationExtension on Operation {
  String get symbol {
    switch (this) {
      case Operation.addition:
        return '+';
      case Operation.subtraction:
        return '-';
      case Operation.multiplication:
        return '×';
      case Operation.division:
        return '÷';
      case Operation.mixed:
        return '?';
    }
  }

  String get name {
    switch (this) {
      case Operation.addition:
        return 'Addition';
      case Operation.subtraction:
        return 'Subtraction';
      case Operation.multiplication:
        return 'Multiplication';
      case Operation.division:
        return 'Division';
      case Operation.mixed:
        return 'Mixed';
    }
  }

  static Operation fromString(String value) {
    switch (value.toLowerCase()) {
      case 'add':
      case 'addition':
        return Operation.addition;
      case 'sub':
      case 'subtraction':
        return Operation.subtraction;
      case 'mul':
      case 'multiplication':
        return Operation.multiplication;
      case 'div':
      case 'division':
        return Operation.division;
      case 'mixed':
      default:
        return Operation.mixed;
    }
  }
}

class Question {
  final String text;
  final int answer;
  final Operation operation;
  final int level;
  final int operand1;
  final int operand2;

  const Question({
    required this.text,
    required this.answer,
    required this.operation,
    required this.level,
    required this.operand1,
    required this.operand2,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          answer == other.answer &&
          operation == other.operation &&
          level == other.level;

  @override
  int get hashCode =>
      text.hashCode ^ answer.hashCode ^ operation.hashCode ^ level.hashCode;

  @override
  String toString() {
    return 'Question{text: $text, answer: $answer, operation: $operation, level: $level}';
  }
}
