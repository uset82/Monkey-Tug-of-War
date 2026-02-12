import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/team.dart';
import '../domain/models/question.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/level_config.dart';
import '../domain/logic/question_generator.dart';
import '../domain/logic/tug_rules.dart';
import '../domain/logic/scoring.dart';

final questionGeneratorProvider = Provider<QuestionGenerator>((ref) {
  return QuestionGenerator();
});

final tugRulesProvider = Provider<TugRules>((ref) {
  return const TugRules();
});

class SettingsState {
  final String teamAName;
  final String teamBName;
  final Operation mode;
  final int level;
  final int timePerQuestionSec;
  final int winThreshold;
  final bool simultaneous;

  const SettingsState({
    this.teamAName = 'Team A',
    this.teamBName = 'Team B',
    this.mode = Operation.addition,
    this.level = 1,
    this.timePerQuestionSec = 10,
    this.winThreshold = 5,
    this.simultaneous = true,
  });

  SettingsState copyWith({
    String? teamAName,
    String? teamBName,
    Operation? mode,
    int? level,
    int? timePerQuestionSec,
    int? winThreshold,
    bool? simultaneous,
  }) {
    return SettingsState(
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      mode: mode ?? this.mode,
      level: level ?? this.level,
      timePerQuestionSec: timePerQuestionSec ?? this.timePerQuestionSec,
      winThreshold: winThreshold ?? this.winThreshold,
      simultaneous: simultaneous ?? this.simultaneous,
    );
  }

  GameSettings toGameSettings() {
    return GameSettings(
      teamAName: teamAName,
      teamBName: teamBName,
      mode: mode,
      level: level,
      timePerQuestionSec: timePerQuestionSec,
      winThreshold: winThreshold,
      simultaneous: simultaneous,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  void setTeamAName(String name) {
    state = state.copyWith(teamAName: name);
  }

  void setTeamBName(String name) {
    state = state.copyWith(teamBName: name);
  }

  void setMode(Operation mode) {
    state = state.copyWith(mode: mode);
  }

  void setLevel(int level) {
    state = state.copyWith(level: level);
  }

  void setTimePerQuestion(int seconds) {
    state = state.copyWith(timePerQuestionSec: seconds);
  }

  void setWinThreshold(int threshold) {
    state = state.copyWith(winThreshold: threshold);
  }

  void setSimultaneous(bool simultaneous) {
    state = state.copyWith(simultaneous: simultaneous);
  }

  void reset() {
    state = const SettingsState();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

enum GameStatus { waiting, playing, paused, finished }

class GameState {
  final Team teamA;
  final Team teamB;
  final Question? questionA;
  final Question? questionB;
  final int ropePosition;
  final int timerValue;
  final GameStatus status;
  final String? winnerTeamId;
  final int level;
  final Operation mode;

  const GameState({
    required this.teamA,
    required this.teamB,
    this.questionA,
    this.questionB,
    this.ropePosition = 0,
    this.timerValue = 10,
    this.status = GameStatus.waiting,
    this.winnerTeamId,
    this.level = 1,
    this.mode = Operation.addition,
  });

  GameState copyWith({
    Team? teamA,
    Team? teamB,
    Question? questionA,
    Question? questionB,
    int? ropePosition,
    int? timerValue,
    GameStatus? status,
    String? winnerTeamId,
    int? level,
    Operation? mode,
    bool clearQuestionA = false,
    bool clearQuestionB = false,
    bool clearWinner = false,
  }) {
    return GameState(
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      questionA: clearQuestionA ? null : (questionA ?? this.questionA),
      questionB: clearQuestionB ? null : (questionB ?? this.questionB),
      ropePosition: ropePosition ?? this.ropePosition,
      timerValue: timerValue ?? this.timerValue,
      status: status ?? this.status,
      winnerTeamId: clearWinner ? null : (winnerTeamId ?? this.winnerTeamId),
      level: level ?? this.level,
      mode: mode ?? this.mode,
    );
  }
}

class GameNotifier extends StateNotifier<GameState> {
  final QuestionGenerator _questionGenerator;
  final TugRules _tugRules;
  final int _timePerQuestion;
  final int _winThreshold;

  GameNotifier({
    required QuestionGenerator questionGenerator,
    required TugRules tugRules,
    required String teamAName,
    required String teamBName,
    required int level,
    required Operation mode,
    required int timePerQuestion,
    required int winThreshold,
  })  : _questionGenerator = questionGenerator,
        _tugRules = tugRules,
        _timePerQuestion = timePerQuestion,
        _winThreshold = winThreshold,
        super(GameState(
          teamA: Team.teamA(name: teamAName),
          teamB: Team.teamB(name: teamBName),
          level: level,
          mode: mode,
        ));

  void startGame() {
    _generateNewQuestions();
    state = state.copyWith(
      status: GameStatus.playing,
      timerValue: _timePerQuestion,
      ropePosition: 0,
    );
  }

  void _generateNewQuestions() {
    final questionA = _questionGenerator.generateQuestion(state.mode, state.level);
    final questionB = _questionGenerator.generateQuestion(state.mode, state.level);
    state = state.copyWith(
      questionA: questionA,
      questionB: questionB,
      timerValue: _timePerQuestion,
    );
  }

  void submitAnswer(TeamId teamId, int answer) {
    if (state.status != GameStatus.playing) return;

    final isTeamA = teamId == TeamId.a;
    final question = isTeamA ? state.questionA : state.questionB;
    if (question == null) return;

    final isCorrect = answer == question.answer;

    if (isCorrect) {
      final updatedTeam = isTeamA
          ? Scoring.processCorrectAnswer(state.teamA)
          : Scoring.processCorrectAnswer(state.teamB);
      
      final newRopePosition = _tugRules.calculateRopePosition(
        currentPosition: state.ropePosition,
        teamId: teamId,
      );

      if (isTeamA) {
        state = state.copyWith(
          teamA: updatedTeam,
          ropePosition: newRopePosition,
        );
      } else {
        state = state.copyWith(
          teamB: updatedTeam,
          ropePosition: newRopePosition,
        );
      }

      final winner = _tugRules.checkWinner(newRopePosition);
      if (winner != WinResult.none) {
        _finishGame(winner);
      } else {
        _generateNewQuestions();
      }
    } else {
      final updatedTeam = isTeamA
          ? Scoring.processWrongAnswer(state.teamA)
          : Scoring.processWrongAnswer(state.teamB);

      if (isTeamA) {
        state = state.copyWith(teamA: updatedTeam);
      } else {
        state = state.copyWith(teamB: updatedTeam);
      }

      _generateNewQuestions();
    }
  }

  void timerTick() {
    if (state.status != GameStatus.playing) return;

    if (state.timerValue > 1) {
      state = state.copyWith(timerValue: state.timerValue - 1);
    } else {
      _handleTimeout();
    }
  }

  void _handleTimeout() {
    final updatedTeamA = Scoring.processWrongAnswer(state.teamA);
    final updatedTeamB = Scoring.processWrongAnswer(state.teamB);
    state = state.copyWith(
      teamA: updatedTeamA,
      teamB: updatedTeamB,
    );
    _generateNewQuestions();
  }

  void _finishGame(WinResult winner) {
    String? winnerId;
    if (winner == WinResult.teamA) {
      winnerId = 'A';
    } else if (winner == WinResult.teamB) {
      winnerId = 'B';
    }

    state = state.copyWith(
      status: GameStatus.finished,
      winnerTeamId: winnerId,
    );
  }

  void pauseGame() {
    if (state.status == GameStatus.playing) {
      state = state.copyWith(status: GameStatus.paused);
    }
  }

  void resumeGame() {
    if (state.status == GameStatus.paused) {
      state = state.copyWith(status: GameStatus.playing);
    }
  }

  void resetGame(String teamAName, String teamBName) {
    state = GameState(
      teamA: Team.teamA(name: teamAName),
      teamB: Team.teamB(name: teamBName),
      level: state.level,
      mode: state.mode,
    );
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  final settings = ref.watch(settingsProvider);
  final questionGenerator = ref.watch(questionGeneratorProvider);
  final tugRules = ref.watch(tugRulesProvider);

  return GameNotifier(
    questionGenerator: questionGenerator,
    tugRules: tugRules,
    teamAName: settings.teamAName,
    teamBName: settings.teamBName,
    level: settings.level,
    mode: settings.mode,
    timePerQuestion: settings.timePerQuestionSec,
    winThreshold: settings.winThreshold,
  );
});
