import 'package:flutter/material.dart';
import '../../app/theme.dart';

class TimerWidget extends StatelessWidget {
  final int timeRemaining;
  final int totalTime;

  const TimerWidget({
    super.key,
    required this.timeRemaining,
    required this.totalTime,
  });

  @override
  Widget build(BuildContext context) {
    final progress = timeRemaining / totalTime;
    final color = timeRemaining <= 3
        ? AppTheme.timerDangerColor
        : timeRemaining <= 5
            ? AppTheme.timerWarningColor
            : Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Center(
                child: Text(
                  '',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
