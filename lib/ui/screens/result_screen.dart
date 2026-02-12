import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../state/providers.dart';

class ResultScreen extends ConsumerWidget {
  final String winnerTeamId;
  final int teamAScore;
  final int teamBScore;
  final int teamACorrect;
  final int teamBCorrect;
  final int teamAWrong;
  final int teamBWrong;
  final int teamABestStreak;
  final int teamBBestStreak;

  const ResultScreen({
    super.key,
    required this.winnerTeamId,
    required this.teamAScore,
    required this.teamBScore,
    required this.teamACorrect,
    required this.teamBCorrect,
    required this.teamAWrong,
    required this.teamBWrong,
    required this.teamABestStreak,
    required this.teamBBestStreak,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isTeamAWinner = winnerTeamId == 'A';
    final winnerName = isTeamAWinner ? settings.teamAName : settings.teamBName;
    final winnerColor = isTeamAWinner ? AppTheme.teamAColor : AppTheme.teamBColor;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              winnerColor.withOpacity(0.3),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events, size: 100, color: winnerColor),
                    const SizedBox(height: 24),
                    Text(
                      'WINNER!',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: winnerColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      winnerName,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: winnerColor,
                          ),
                    ),
                    const SizedBox(height: 48),
                    _buildScoreCard(context, settings, isTeamAWinner),
                    const SizedBox(height: 32),
                    _buildButtons(context, ref),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(BuildContext context, SettingsState settings, bool isTeamAWinner) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTeamScore(
                    context,
                    settings.teamAName,
                    teamAScore,
                    teamACorrect,
                    teamAWrong,
                    teamABestStreak,
                    AppTheme.teamAColor,
                  ),
                ),
                Container(width: 2, height: 120, color: Theme.of(context).dividerColor),
                Expanded(
                  child: _buildTeamScore(
                    context,
                    settings.teamBName,
                    teamBScore,
                    teamBCorrect,
                    teamBWrong,
                    teamBBestStreak,
                    AppTheme.teamBColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamScore(
    BuildContext context,
    String name,
    int score,
    int correct,
    int wrong,
    int bestStreak,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          '',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(color: color),
        ),
        const SizedBox(height: 16),
        Text('Correct: '),
        Text('Wrong: '),
        Text('Best Streak: '),
      ],
    );
  }

  Widget _buildButtons(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            final settings = ref.read(settingsProvider);
            ref.read(gameProvider.notifier).resetGame(settings.teamAName, settings.teamBName);
            ref.read(gameProvider.notifier).startGame();
            context.go('/game');
          },
          icon: const Icon(Icons.replay),
          label: const Text('Play Again'),
        ),
        const SizedBox(width: 24),
        OutlinedButton.icon(
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.settings),
          label: const Text('New Setup'),
        ),
      ],
    );
  }
}
