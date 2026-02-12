import '../models/question.dart';

class LevelConfig {
  final int level;
  final String name;
  final int minNumber;
  final int maxNumber;
  final bool allowNegative;
  final bool allowCarryBorrow;
  final int timePerQuestionSec;
  final int pullStrength;
  final List<Operation> allowedOperations;

  const LevelConfig({
    required this.level,
    required this.name,
    required this.minNumber,
    required this.maxNumber,
    this.allowNegative = false,
    this.allowCarryBorrow = true,
    this.timePerQuestionSec = 10,
    this.pullStrength = 1,
    this.allowedOperations = const [Operation.addition],
  });

  static const List<LevelConfig> presets = [
    LevelConfig(
      level: 1,
      name: 'Level 1: Basic Addition & Subtraction',
      minNumber: 0,
      maxNumber: 10,
      allowNegative: false,
      allowCarryBorrow: false,
      timePerQuestionSec: 15,
      pullStrength: 1,
      allowedOperations: [Operation.addition, Operation.subtraction],
    ),
    LevelConfig(
      level: 2,
      name: 'Level 2: Addition & Subtraction with Carry/Borrow',
      minNumber: 0,
      maxNumber: 20,
      allowNegative: false,
      allowCarryBorrow: true,
      timePerQuestionSec: 12,
      pullStrength: 1,
      allowedOperations: [Operation.addition, Operation.subtraction],
    ),
    LevelConfig(
      level: 3,
      name: 'Level 3: Multiplication Tables 1-5',
      minNumber: 1,
      maxNumber: 5,
      allowNegative: false,
      allowCarryBorrow: true,
      timePerQuestionSec: 10,
      pullStrength: 1,
      allowedOperations: [Operation.multiplication],
    ),
    LevelConfig(
      level: 4,
      name: 'Level 4: Multiplication Tables 1-10',
      minNumber: 1,
      maxNumber: 10,
      allowNegative: false,
      allowCarryBorrow: true,
      timePerQuestionSec: 8,
      pullStrength: 1,
      allowedOperations: [Operation.multiplication],
    ),
    LevelConfig(
      level: 5,
      name: 'Level 5: Division (Exact)',
      minNumber: 1,
      maxNumber: 10,
      allowNegative: false,
      allowCarryBorrow: true,
      timePerQuestionSec: 10,
      pullStrength: 1,
      allowedOperations: [Operation.division],
    ),
    LevelConfig(
      level: 6,
      name: 'Level 6: Mixed Operations',
      minNumber: 1,
      maxNumber: 10,
      allowNegative: false,
      allowCarryBorrow: true,
      timePerQuestionSec: 8,
      pullStrength: 1,
      allowedOperations: [
        Operation.addition,
        Operation.subtraction,
        Operation.multiplication,
        Operation.division,
      ],
    ),
  ];

  static LevelConfig getByLevel(int level) {
    return presets.firstWhere(
      (config) => config.level == level,
      orElse: () => presets[0],
    );
  }

  static List<int> get availableLevels => presets.map((c) => c.level).toList();

  @override
  String toString() {
    return 'LevelConfig{level: $level, name: $name}';
  }
}
