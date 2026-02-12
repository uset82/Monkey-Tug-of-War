import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/team.dart';
import '../../state/providers.dart';
import '../widgets/animated_scoreboard.dart';
import '../widgets/animated_team_panel.dart';
import '../widgets/animated_timer_widget.dart';
import '../widgets/animated_monkey.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  
  // Feedback state
  bool _showTeamACorrect = false;
  bool _showTeamAWrong = false;
  bool _showTeamBCorrect = false;
  bool _showTeamBWrong = false;
  int _lastTeamAScore = 0;
  int _lastTeamBScore = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final gameState = ref.read(gameProvider);
      if (gameState.status == GameStatus.playing) {
        ref.read(gameProvider.notifier).timerTick();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _checkFeedback(Team teamA, Team teamB) {
    if (teamA.score > _lastTeamAScore) {
      setState(() {
        _showTeamACorrect = true;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showTeamACorrect = false;
          });
        }
      });
    } else if (teamA.score == _lastTeamAScore && _showTeamACorrect) {
      // Score unchanged but feedback was shown, reset
    }
    
    if (teamB.score > _lastTeamBScore) {
      setState(() {
        _showTeamBCorrect = true;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showTeamBCorrect = false;
          });
        }
      });
    }
    
    _lastTeamAScore = teamA.score;
    _lastTeamBScore = teamB.score;
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);

    _checkFeedback(gameState.teamA, gameState.teamB);

    ref.listen<GameState>(gameProvider, (previous, next) {
      if (next.status == GameStatus.finished && next.winnerTeamId != null) {
        context.go('/result', extra: {
          'winnerTeamId': next.winnerTeamId,
          'teamAScore': next.teamA.score,
          'teamBScore': next.teamB.score,
          'teamACorrect': next.teamA.correctCount,
          'teamBCorrect': next.teamB.correctCount,
          'teamAWrong': next.teamA.wrongCount,
          'teamBWrong': next.teamB.wrongCount,
          'teamABestStreak': next.teamA.bestStreak,
          'teamBBestStreak': next.teamB.bestStreak,
        });
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          // Light blue sky background for the entire game
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFB8D8F0), // Light sky blue
              Color(0xFFD4E8F5), // Slightly lighter
              Color(0xFFE8F4E8), // Transition to greenish
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Scoreboard ---
              AnimatedScoreboard(
                teamA: gameState.teamA,
                teamB: gameState.teamB,
                ropePosition: gameState.ropePosition,
                winThreshold: settings.winThreshold,
                showCelebration: gameState.status == GameStatus.finished,
                winningTeamId: gameState.winnerTeamId,
              ),

              // --- Tug of War Scene ---
              _buildTugOfWarScene(gameState, settings),

              // --- Team Panels & Controls ---
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedTeamPanel(
                        team: gameState.teamA,
                        question: gameState.questionA,
                        isTeamA: true,
                        showCorrectFeedback: _showTeamACorrect,
                        showWrongFeedback: _showTeamAWrong,
                        onSubmit: (answer) {
                          ref.read(gameProvider.notifier).submitAnswer(TeamId.a, answer);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedTimerWidget(
                            timeRemaining: gameState.timerValue,
                            totalTime: settings.timePerQuestionSec,
                          ),
                          const SizedBox(height: 16),
                          _buildControlButtons(context, ref, gameState.status),
                        ],
                      ),
                    ),
                    Expanded(
                      child: AnimatedTeamPanel(
                        team: gameState.teamB,
                        question: gameState.questionB,
                        isTeamA: false,
                        showCorrectFeedback: _showTeamBCorrect,
                        showWrongFeedback: _showTeamBWrong,
                        onSubmit: (answer) {
                          ref.read(gameProvider.notifier).submitAnswer(TeamId.b, answer);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The main tug-of-war scene with monkeys, rope, ground, and center line
  Widget _buildTugOfWarScene(GameState gameState, SettingsState settings) {
    final ropeSlideOffset = _calcRopeSlide(gameState.ropePosition, settings.winThreshold);

    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // --- Green grass ground ---
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 40,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF6DAF4A),
                    Color(0xFF4A8C2A),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
            ),
          ),

          // --- Dashed center line ---
          Positioned.fill(
            child: CustomPaint(
              painter: _CenterLinePainter(),
            ),
          ),

          // --- Monkey teams + Rope (animated slide) ---
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(ropeSlideOffset, 0, 0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  // Team A monkeys (left side)
                  MonkeyTeam(
                    isTeamA: true,
                    teamScore: gameState.teamA.score,
                    opponentScore: gameState.teamB.score,
                    isPulling: gameState.ropePosition > 0,
                  ),

                  // Rope between monkeys
                  Expanded(
                    child: _buildEnhancedRope(
                      gameState.ropePosition,
                      settings.winThreshold,
                    ),
                  ),

                  // Team B monkeys (right side)
                  MonkeyTeam(
                    isTeamA: false,
                    teamScore: gameState.teamB.score,
                    opponentScore: gameState.teamA.score,
                    isPulling: gameState.ropePosition < 0,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _calcRopeSlide(int ropePosition, int winThreshold) {
    // Slight horizontal shift of the whole scene based on who is winning
    return (ropePosition / winThreshold.clamp(1, 100)) * 20.0;
  }

  /// Enhanced rope with texture, red flag marker, and slight sag
  Widget _buildEnhancedRope(int ropePosition, int winThreshold) {
    return SizedBox(
      height: 60,
      child: CustomPaint(
        painter: _RopePainter(
          ropePosition: ropePosition,
          winThreshold: winThreshold,
        ),
      ),
    );
  }




  Widget _buildControlButtons(BuildContext context, WidgetRef ref, GameStatus status) {
    final notifier = ref.read(gameProvider.notifier);
    
    return Column(
      children: [
        if (status == GameStatus.playing)
          _buildAnimatedButton(
            icon: Icons.pause_circle,
            color: Colors.orange,
            onPressed: notifier.pauseGame,
            tooltip: 'Pause',
          )
        else if (status == GameStatus.paused)
          _buildAnimatedButton(
            icon: Icons.play_circle,
            color: Colors.green,
            onPressed: notifier.resumeGame,
            tooltip: 'Resume',
          ),
        _buildAnimatedButton(
          icon: Icons.home,
          color: Colors.grey,
          onPressed: () => context.go('/'),
          tooltip: 'Home',
        ),
      ],
    );
  }

  Widget _buildAnimatedButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(30),
          child: Tooltip(
            message: tooltip,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 32, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Custom Painters for the tug-of-war scene
// ──────────────────────────────────────────────

/// Draws a dashed vertical center line
class _CenterLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF555555).withOpacity(0.5)
      ..strokeWidth = 2;

    final centerX = size.width / 2;
    const dashHeight = 8.0;
    const gapHeight = 6.0;

    double y = 10;
    while (y < size.height - 10) {
      canvas.drawLine(
        Offset(centerX, y),
        Offset(centerX, (y + dashHeight).clamp(0, size.height - 10)),
        paint,
      );
      y += dashHeight + gapHeight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws the rope with texture and a red flag/ribbon marker
class _RopePainter extends CustomPainter {
  final int ropePosition;
  final int winThreshold;

  _RopePainter({required this.ropePosition, required this.winThreshold});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Rope offset based on position
    final normalizedPos = ropePosition / winThreshold.clamp(1, 100);
    final flagOffset = normalizedPos * (size.width * 0.2);

    // --- Main rope ---
    final ropePaint = Paint()
      ..color = const Color(0xFF8B6914)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final ropeOutline = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    // Slight catenary sag
    final ropePath = Path();
    ropePath.moveTo(0, cy);
    ropePath.quadraticBezierTo(cx, cy + 6, size.width, cy);

    final ropeOutlinePath = Path();
    ropeOutlinePath.moveTo(0, cy);
    ropeOutlinePath.quadraticBezierTo(cx, cy + 6, size.width, cy);

    canvas.drawPath(ropeOutlinePath, ropeOutline..style = PaintingStyle.stroke);
    canvas.drawPath(ropePath, ropePaint..style = PaintingStyle.stroke);

    // Rope texture lines (twist marks)
    final twistPaint = Paint()
      ..color = const Color(0xFFA0842A).withOpacity(0.6)
      ..strokeWidth = 1;
    for (double tx = 12; tx < size.width - 12; tx += 14) {
      final sagY = 6 * math.sin((tx / size.width) * math.pi);
      canvas.drawLine(
        Offset(tx, cy - 3 + sagY * 0.5),
        Offset(tx + 5, cy + 3 + sagY * 0.5),
        twistPaint,
      );
    }

    // --- Red flag / ribbon marker ---
    final flagX = cx + flagOffset;
    final flagY = cy - 3;

    // Flag pole
    canvas.drawLine(
      Offset(flagX, flagY),
      Offset(flagX, flagY + 22),
      Paint()..color = const Color(0xFF5D4037)..strokeWidth = 2,
    );

    // Red ribbon
    final ribbonPaint = Paint()..color = const Color(0xFFE53935);
    final ribbonPath = Path();
    ribbonPath.moveTo(flagX - 6, flagY + 4);
    ribbonPath.lineTo(flagX + 6, flagY + 4);
    ribbonPath.lineTo(flagX + 4, flagY + 12);
    ribbonPath.lineTo(flagX + 6, flagY + 20);
    ribbonPath.lineTo(flagX, flagY + 17);
    ribbonPath.lineTo(flagX - 6, flagY + 20);
    ribbonPath.lineTo(flagX - 4, flagY + 12);
    ribbonPath.close();
    canvas.drawPath(ribbonPath, ribbonPaint);
    canvas.drawPath(ribbonPath, Paint()
      ..color = const Color(0xFFB71C1C)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke);

    // Red knot at rope
    canvas.drawCircle(Offset(flagX, cy + 1), 5, Paint()..color = const Color(0xFFE53935));
    canvas.drawCircle(Offset(flagX, cy + 1), 5, Paint()
      ..color = const Color(0xFFB71C1C)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _RopePainter oldDelegate) {
    return oldDelegate.ropePosition != ropePosition ||
        oldDelegate.winThreshold != winThreshold;
  }
}
