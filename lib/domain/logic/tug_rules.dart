import '../models/team.dart';

enum WinResult { none, teamA, teamB }

class TugRules {
  final int winThreshold;
  final int pullStrength;

  const TugRules({
    this.winThreshold = 5,
    this.pullStrength = 1,
  });

  /// Calculate new rope position after a team's correct answer
  /// Team A correct moves rope positive (toward A/left)
  /// Team B correct moves rope negative (toward B/right)
  int calculateRopePosition({
    required int currentPosition,
    required TeamId teamId,
    int? bonusMultiplier,
  }) {
    final effectivePull = bonusMultiplier != null 
        ? pullStrength * bonusMultiplier 
        : pullStrength;

    if (teamId == TeamId.a) {
      return currentPosition + effectivePull;
    } else {
      return currentPosition - effectivePull;
    }
  }

  /// Check if there's a winner based on the current rope position
  WinResult checkWinner(int ropePosition) {
    if (ropePosition >= winThreshold) {
      return WinResult.teamA;
    } else if (ropePosition <= -winThreshold) {
      return WinResult.teamB;
    }
    return WinResult.none;
  }

  /// Check if rope position is at threshold (for win condition)
  bool isAtThreshold(int ropePosition) {
    return ropePosition.abs() >= winThreshold;
  }

  /// Get rope position as a normalized value (-1 to 1)
  double getNormalizedPosition(int ropePosition) {
    return ropePosition / winThreshold;
  }

  /// Calculate how close each team is to winning (0-100%)
  Map<TeamId, double> getWinProgress(int ropePosition) {
    final teamAProgress = ((winThreshold + ropePosition) / (winThreshold * 2)).clamp(0.0, 1.0);
    final teamBProgress = ((winThreshold - ropePosition) / (winThreshold * 2)).clamp(0.0, 1.0);
    return {
      TeamId.a: teamAProgress,
      TeamId.b: teamBProgress,
    };
  }
}
