import '../models/team.dart';

class Scoring {
  static const int streakBonusThreshold = 3;
  static const int streakBonusMultiplier = 2;

  static bool isStreakBonus(int streak) {
    return streak > 0 && streak % streakBonusThreshold == 0;
  }

  static int calculateScore({
    required int currentScore,
    required int currentStreak,
  }) {
    int scoreIncrement = 1;
    if (isStreakBonus(currentStreak + 1)) {
      scoreIncrement *= streakBonusMultiplier;
    }
    return scoreIncrement;
  }

  static Team processCorrectAnswer(Team team) {
    final newStreak = team.streak + 1;
    final scoreIncrement = calculateScore(
      currentScore: team.score,
      currentStreak: team.streak,
    );
    final newBestStreak = newStreak > team.bestStreak ? newStreak : team.bestStreak;
    
    return team.copyWith(
      score: team.score + scoreIncrement,
      streak: newStreak,
      correctCount: team.correctCount + 1,
      bestStreak: newBestStreak,
    );
  }

  static Team processWrongAnswer(Team team) {
    return team.copyWith(
      streak: 0,
      wrongCount: team.wrongCount + 1,
    );
  }

  static Team resetTeam(Team team, String newName) {
    return Team(
      id: team.id,
      name: newName,
      score: 0,
      streak: 0,
      correctCount: 0,
      wrongCount: 0,
      bestStreak: 0,
    );
  }
}
