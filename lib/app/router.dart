import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../ui/screens/setup_screen.dart';
import '../ui/screens/game_screen.dart';
import '../ui/screens/result_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'setup',
        builder: (context, state) => const SetupScreen(),
      ),
      GoRoute(
        path: '/game',
        name: 'game',
        builder: (context, state) => const GameScreen(),
      ),
      GoRoute(
        path: '/result',
        name: 'result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ResultScreen(
            winnerTeamId: extra?['winnerTeamId'] ?? 'A',
            teamAScore: extra?['teamAScore'] ?? 0,
            teamBScore: extra?['teamBScore'] ?? 0,
            teamACorrect: extra?['teamACorrect'] ?? 0,
            teamBCorrect: extra?['teamBCorrect'] ?? 0,
            teamAWrong: extra?['teamAWrong'] ?? 0,
            teamBWrong: extra?['teamBWrong'] ?? 0,
            teamABestStreak: extra?['teamABestStreak'] ?? 0,
            teamBBestStreak: extra?['teamBBestStreak'] ?? 0,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
