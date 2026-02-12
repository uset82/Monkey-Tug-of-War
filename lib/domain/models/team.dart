enum TeamId { a, b }

class Team {
  final TeamId id;
  final String name;
  final int score;
  final int streak;
  final int correctCount;
  final int wrongCount;
  final int bestStreak;

  const Team({
    required this.id,
    required this.name,
    this.score = 0,
    this.streak = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.bestStreak = 0,
  });

  factory Team.teamA({String name = 'Team A'}) {
    return Team(id: TeamId.a, name: name);
  }

  factory Team.teamB({String name = 'Team B'}) {
    return Team(id: TeamId.b, name: name);
  }

  Team copyWith({
    TeamId? id,
    String? name,
    int? score,
    int? streak,
    int? correctCount,
    int? wrongCount,
    int? bestStreak,
  }) {
    return Team(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
      streak: streak ?? this.streak,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      bestStreak: bestStreak ?? this.bestStreak,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Team &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          score == other.score &&
          streak == other.streak &&
          correctCount == other.correctCount &&
          wrongCount == other.wrongCount &&
          bestStreak == other.bestStreak;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      score.hashCode ^
      streak.hashCode ^
      correctCount.hashCode ^
      wrongCount.hashCode ^
      bestStreak.hashCode;

  @override
  String toString() {
    return 'Team{id: $id, name: $name, score: $score, streak: $streak}';
  }
}
