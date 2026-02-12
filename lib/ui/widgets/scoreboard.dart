import 'package:flutter/material.dart';
import '../../domain/models/team.dart';
import '../../app/theme.dart';

class Scoreboard extends StatelessWidget {
  final Team teamA;
  final Team teamB;
  final int ropePosition;

  const Scoreboard({
    super.key,
    required this.teamA,
    required this.teamB,
    required this.ropePosition,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTeamInfo(context, teamA, AppTheme.teamAColor, TextAlign.left),
          ),
          Expanded(
            child: _buildRopeIndicator(context),
          ),
          Expanded(
            child: _buildTeamInfo(context, teamB, AppTheme.teamBColor, TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamInfo(BuildContext context, Team team, Color color, TextAlign alignment) {
    return Column(
      crossAxisAlignment: alignment == TextAlign.left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          team.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
          textAlign: alignment,
        ),
        Text(
          'Score: ',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: alignment,
        ),
      ],
    );
  }

  Widget _buildRopeIndicator(BuildContext context) {
    final progress = (ropePosition + 10) / 20; // Normalize to 0-1 range (assuming max is 10)
    
    return Column(
      children: [
        Container(
          height: 20,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            children: [
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.teamAColor, AppTheme.teamBColor],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ROPE',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
