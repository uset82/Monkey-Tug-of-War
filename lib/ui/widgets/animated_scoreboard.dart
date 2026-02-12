import 'package:flutter/material.dart';
import '../../domain/models/team.dart';
import '../../app/theme.dart';

class AnimatedScoreboard extends StatefulWidget {
  final Team teamA;
  final Team teamB;
  final int ropePosition;
  final int winThreshold;
  final bool showCelebration;
  final String? winningTeamId;

  const AnimatedScoreboard({
    super.key,
    required this.teamA,
    required this.teamB,
    required this.ropePosition,
    this.winThreshold = 5,
    this.showCelebration = false,
    this.winningTeamId,
  });

  @override
  State<AnimatedScoreboard> createState() => _AnimatedScoreboardState();
}

class _AnimatedScoreboardState extends State<AnimatedScoreboard>
    with TickerProviderStateMixin {
  late AnimationController _ropeController;
  late AnimationController _celebrationController;
  late Animation<double> _ropeAnimation;
  late Animation<double> _celebrationScale;
  late Animation<double> _celebrationOpacity;
  
  int _displayedRopePosition = 0;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _displayedRopePosition = widget.ropePosition;
    
    _ropeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _ropeAnimation = CurvedAnimation(
      parent: _ropeController,
      curve: Curves.easeOutBack,
    );

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _celebrationScale = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    _celebrationOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _celebrationController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void didUpdateWidget(AnimatedScoreboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.ropePosition != widget.ropePosition) {
      _animateRope(oldWidget.ropePosition, widget.ropePosition);
    }
    
    if (widget.showCelebration && !oldWidget.showCelebration) {
      _celebrationController.forward(from: 0);
    }
  }

  void _animateRope(int from, int to) {
    setState(() {
      _isAnimating = true;
    });
    
    _ropeController.forward(from: 0).then((_) {
      setState(() {
        _displayedRopePosition = to;
        _isAnimating = false;
      });
    });
  }

  @override
  void dispose() {
    _ropeController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_ropeAnimation, _celebrationController]),
      builder: (context, child) {
        final animatedPosition = _isAnimating
            ? _displayedRopePosition + (_ropeAnimation.value * (widget.ropePosition - _displayedRopePosition))
            : widget.ropePosition;
            
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.teamAColor.withOpacity(0.1),
                AppTheme.teamBColor.withOpacity(0.1),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTeamInfo(context, widget.teamA, AppTheme.teamAColor, TextAlign.left),
                      ),
                      Expanded(
                        child: _buildAnimatedRope(context, animatedPosition.round()),
                      ),
                      Expanded(
                        child: _buildTeamInfo(context, widget.teamB, AppTheme.teamBColor, TextAlign.right),
                      ),
                    ],
                  ),
                ],
              ),
              if (widget.showCelebration && widget.winningTeamId != null)
                Positioned.fill(
                  child: _buildCelebration(widget.winningTeamId!),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTeamInfo(BuildContext context, Team team, Color color, TextAlign alignment) {
    return Column(
      crossAxisAlignment: alignment == TextAlign.left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (alignment == TextAlign.left) _buildMiniCharacter(color, true),
            Text(
              team.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: alignment,
            ),
            if (alignment == TextAlign.right) _buildMiniCharacter(color, false),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Score: ',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          textAlign: alignment,
        ),
        if (team.streak > 0)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'x Streak!',
              style: TextStyle(
                color: Colors.orange[700],
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMiniCharacter(Color color, bool isLeft) {
    return Container(
      width: 24,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          isLeft ? Icons.arrow_back : Icons.arrow_forward,
          size: 14,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildAnimatedRope(BuildContext context, int position) {
    final progress = (position + widget.winThreshold) / (widget.winThreshold * 2);
    final clampedProgress = progress.clamp(0.0, 1.0);
    
    // Calculate tension for wobble effect
    final isHighTension = position.abs() >= widget.winThreshold - 1;
    
    return Column(
      children: [
        Container(
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHighTension ? Colors.orange : Colors.grey[400]!,
              width: isHighTension ? 3 : 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                // Background
                Container(color: Colors.grey[200]),
                // Team A progress (left side - blue)
                FractionallySizedBox(
                  widthFactor: clampedProgress,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.teamAColor,
                          AppTheme.teamAColor.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                // Team B progress (right side - red)
                FractionallySizedBox(
                  widthFactor: 1 - clampedProgress,
                  alignment: Alignment.centerRight,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.teamBColor.withOpacity(0.7),
                          AppTheme.teamBColor,
                        ],
                      ),
                    ),
                  ),
                ),
                // Rope center marker
                Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isHighTension ? 8 : 4,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isHighTension ? Colors.orange : Colors.black87,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: isHighTension
                          ? [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.6),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
                // Tension lines
                if (isHighTension)
                  Positioned.fill(
                    child: _buildTensionEffect(),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.flag, color: AppTheme.teamAColor, size: 20),
            Text(
              'TUG OF WAR',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
            ),
            Icon(Icons.flag, color: AppTheme.teamBColor, size: 20),
          ],
        ),
      ],
    );
  }

  Widget _buildTensionEffect() {
    return AnimatedBuilder(
      animation: _ropeController,
      builder: (context, child) {
        return CustomPaint(
          painter: TensionPainter(
            progress: _ropeController.value,
            color: Colors.orange,
          ),
        );
      },
    );
  }

  Widget _buildCelebration(String winningTeamId) {
    final color = winningTeamId == 'A' ? AppTheme.teamAColor : AppTheme.teamBColor;
    
    return IgnorePointer(
      child: Center(
        child: Transform.scale(
          scale: _celebrationScale.value,
          child: Opacity(
            opacity: _celebrationOpacity.value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events,
                  size: 80,
                  color: color,
                ),
                const SizedBox(height: 8),
                Text(
                  'WINNER!',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: color,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TensionPainter extends CustomPainter {
  final double progress;
  final Color color;

  TensionPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final waveOffset = (progress * 10).toInt();
    for (int i = 0; i < 3; i++) {
      final y = size.height / 2 + (i - 1) * 8;
      final path = Path();
      path.moveTo(0, y);
      for (double x = 0; x < size.width; x += 10) {
        path.lineTo(x, y + (x.toInt() + waveOffset) % 6 - 3);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant TensionPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
