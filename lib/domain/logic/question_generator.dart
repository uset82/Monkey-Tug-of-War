import 'dart:math';
import '../models/question.dart';
import '../models/level_config.dart';

class QuestionGenerator {
  final Random _random = Random();

  Question generateQuestion(Operation operation, int level) {
    final config = LevelConfig.getByLevel(level);
    
    // For mixed mode, pick a random operation from allowed ones
    final effectiveOperation = operation == Operation.mixed
        ? config.allowedOperations[_random.nextInt(config.allowedOperations.length)]
        : operation;

    switch (effectiveOperation) {
      case Operation.addition:
        return _generateAddition(config);
      case Operation.subtraction:
        return _generateSubtraction(config);
      case Operation.multiplication:
        return _generateMultiplication(config);
      case Operation.division:
        return _generateDivision(config);
      case Operation.mixed:
        // Should not reach here as it's handled above
        return _generateAddition(config);
    }
  }

  Question _generateAddition(LevelConfig config) {
    final a = _randomInRange(config.minNumber, config.maxNumber);
    final b = _randomInRange(config.minNumber, config.maxNumber);
    final answer = a + b;
    return Question(
      text: '$a + $b = ?',
      answer: answer,
      operation: Operation.addition,
      level: config.level,
      operand1: a,
      operand2: b,
    );
  }

  Question _generateSubtraction(LevelConfig config) {
    int a, b;
    
    if (config.allowNegative) {
      // Allow negative results
      a = _randomInRange(config.minNumber, config.maxNumber);
      b = _randomInRange(config.minNumber, config.maxNumber);
    } else {
      // Ensure non-negative result (a >= b)
      a = _randomInRange(config.minNumber, config.maxNumber);
      b = _randomInRange(config.minNumber, a);
    }
    
    final answer = a - b;
    return Question(
      text: '$a - $b = ?',
      answer: answer,
      operation: Operation.subtraction,
      level: config.level,
      operand1: a,
      operand2: b,
    );
  }

  Question _generateMultiplication(LevelConfig config) {
    final a = _randomInRange(config.minNumber, config.maxNumber);
    final b = _randomInRange(config.minNumber, config.maxNumber);
    final answer = a * b;
    return Question(
      text: '$a × $b = ?',
      answer: answer,
      operation: Operation.multiplication,
      level: config.level,
      operand1: a,
      operand2: b,
    );
  }

  Question _generateDivision(LevelConfig config) {
    // Division: pick divisor and quotient, then compute dividend
    // This ensures integer results
    final b = _randomInRange(
      config.minNumber == 0 ? 1 : config.minNumber, 
      config.maxNumber
    );
    final q = _randomInRange(
      config.minNumber == 0 ? 1 : config.minNumber, 
      config.maxNumber
    );
    final a = b * q; // dividend = divisor * quotient
    
    return Question(
      text: '$a ÷ $b = ?',
      answer: q,
      operation: Operation.division,
      level: config.level,
      operand1: a,
      operand2: b,
    );
  }

  int _randomInRange(int min, int max) {
    if (min >= max) return min;
    return min + _random.nextInt(max - min + 1);
  }
}
