import 'package:flutter/material.dart';
import '../../app/theme.dart';

class AnimatedTimerWidget extends StatefulWidget {
  final int timeRemaining;
  final int totalTime;

  const AnimatedTimerWidget({
    super.key,
    required this.timeRemaining,
    required this.totalTime,
  });

  @override
  State<AnimatedTimerWidget> createState() => _AnimatedTimerWidgetState();
}

class _AnimatedTimerWidgetState extends State<AnimatedTimerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _rotationAnimation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.timeRemaining <= 3 && oldWidget.timeRemaining > 3) {
      _pulseController.repeat(reverse: true);
    } else if (widget.timeRemaining > 3 && oldWidget.timeRemaining <= 3) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.timeRemaining / widget.totalTime;
    final isWarning = widget.timeRemaining <= 5;
    final isDanger = widget.timeRemaining <= 3;

    Color timerColor;
    if (isDanger) {
      timerColor = AppTheme.timerDangerColor;
    } else if (isWarning) {
      timerColor = AppTheme.timerWarningColor;
    } else {
      timerColor = Theme.of(context).colorScheme.primary;
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: isDanger ? _pulseAnimation.value : 1.0,
          child: Transform.rotate(
            angle: isDanger ? _rotationAnimation.value : 0,
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDanger ? Colors.red : Colors.grey[300]!,
                      width: isDanger ? 4 : 3,
                    ),
                    boxShadow: isDanger
                        ? [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background circle
                      CircularProgressIndicator(
                        value: 1.0,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[200]!,
                        ),
                      ),
                      // Progress indicator
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: progress, end: progress),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                            strokeCap: StrokeCap.round,
                          );
                        },
                      ),
                      // Time text
                      Center(
                        child: Text(
                          '',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: timerColor,
                                fontWeight: FontWeight.bold,
                                shadows: isDanger
                                    ? [
                                        Shadow(
                                          color: Colors.red.withOpacity(0.5),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDanger)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _buildDangerIndicator(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDangerIndicator() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(value * 0.8),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning, color: Colors.white, size: 14),
              const SizedBox(width: 4),
              const Text(
                'HURRY!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
