import '../models/question.dart';

class GameSettings {
  final Operation mode;
  final int level;
  final int timePerQuestionSec;
  final int pullStrength;
  final int winThreshold;
  final bool simultaneous;
  final String teamAName;
  final String teamBName;

  const GameSettings({
    this.mode = Operation.addition,
    this.level = 1,
    this.timePerQuestionSec = 10,
    this.pullStrength = 1,
    this.winThreshold = 5,
    this.simultaneous = true,
    this.teamAName = 'Team A',
    this.teamBName = 'Team B',
  });

  GameSettings copyWith({
    Operation? mode,
    int? level,
    int? timePerQuestionSec,
    int? pullStrength,
    int? winThreshold,
    bool? simultaneous,
    String? teamAName,
    String? teamBName,
  }) {
    return GameSettings(
      mode: mode ?? this.mode,
      level: level ?? this.level,
      timePerQuestionSec: timePerQuestionSec ?? this.timePerQuestionSec,
      pullStrength: pullStrength ?? this.pullStrength,
      winThreshold: winThreshold ?? this.winThreshold,
      simultaneous: simultaneous ?? this.simultaneous,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameSettings &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          level == other.level &&
          timePerQuestionSec == other.timePerQuestionSec &&
          pullStrength == other.pullStrength &&
          winThreshold == other.winThreshold &&
          simultaneous == other.simultaneous &&
          teamAName == other.teamAName &&
          teamBName == other.teamBName;

  @override
  int get hashCode =>
      mode.hashCode ^
      level.hashCode ^
      timePerQuestionSec.hashCode ^
      pullStrength.hashCode ^
      winThreshold.hashCode ^
      simultaneous.hashCode ^
      teamAName.hashCode ^
      teamBName.hashCode;

  @override
  String toString() {
    return 'GameSettings{mode: $mode, level: $level, timePerQuestionSec: $timePerQuestionSec, winThreshold: $winThreshold}';
  }
}
