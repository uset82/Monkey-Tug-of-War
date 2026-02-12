import 'package:flutter/material.dart';
import '../../domain/models/team.dart';
import '../../domain/models/question.dart';
import '../../app/theme.dart';
import 'keypad.dart';

class AnimatedTeamPanel extends StatefulWidget {
  final Team team;
  final Question? question;
  final bool isTeamA;
  final Function(int) onSubmit;
  final bool showCorrectFeedback;
  final bool showWrongFeedback;

  const AnimatedTeamPanel({
    super.key,
    required this.team,
    required this.question,
    required this.isTeamA,
    required this.onSubmit,
    this.showCorrectFeedback = false,
    this.showWrongFeedback = false,
  });

  @override
  State<AnimatedTeamPanel> createState() => _AnimatedTeamPanelState();
}

class _AnimatedTeamPanelState extends State<AnimatedTeamPanel> with TickerProviderStateMixin {
  String _inputValue = '';
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _flashController;
  late Animation<Color?> _flashAnimation;

  @override
  void initState() {
    super.initState();
    
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );

    _flashController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _flashAnimation = ColorTween(
      begin: Colors.transparent,
      end: AppTheme.correctColor.withOpacity(0.3),
    ).animate(CurvedAnimation(parent: _flashController, curve: Curves.easeIn));
  }

  @override
  void didUpdateWidget(AnimatedTeamPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.showCorrectFeedback && !oldWidget.showCorrectFeedback) {
      _flashController.forward().then((_) => _flashController.reverse());
    }
    
    if (widget.showWrongFeedback && !oldWidget.showWrongFeedback) {
      _shakeController.forward().then((_) => _shakeController.reverse());
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String key) {
    setState(() {
      if (key == 'DEL') {
        if (_inputValue.isNotEmpty) {
          _inputValue = _inputValue.substring(0, _inputValue.length - 1);
        }
      } else if (key == 'SUBMIT') {
        if (_inputValue.isNotEmpty) {
          final answer = int.tryParse(_inputValue);
          if (answer != null) {
            widget.onSubmit(answer);
            _inputValue = '';
          }
        }
      } else {
        if (_inputValue.length < 6) {
          _inputValue += key;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = widget.isTeamA ? AppTheme.teamAColor : AppTheme.teamBColor;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeAnimation, _flashAnimation]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value * ((_shakeController.value * 10).toInt() % 2 == 0 ? 1 : -1), 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  teamColor.withOpacity(0.1),
                  teamColor.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: _flashAnimation.value ?? teamColor,
                width: 3,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: teamColor.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildCharacterRow(teamColor),
                const SizedBox(height: 8),
                _buildTeamHeader(context, teamColor),
                const SizedBox(height: 8),
                _buildScoreDisplay(context, teamColor),
                if (widget.team.streak > 0) _buildStreakBadge(context),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: _buildQuestionDisplay(context, teamColor),
                  ),
                ),
                _buildInputDisplay(context, teamColor),
                const SizedBox(height: 12),
                Keypad(onKeyPressed: _onKeyPressed),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCharacterRow(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: widget.team.score > index ? 1 : 0.7),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Container(
              width: 32 + (value * 8),
              height: 32 + (value * 8),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(value),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: value > 0.8
                    ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8, spreadRadius: 2)]
                    : null,
              ),
              child: Icon(Icons.person, size: 16 + (value * 8), color: Colors.white),
            );
          },
        );
      }),
    );
  }

  Widget _buildTeamHeader(BuildContext context, Color teamColor) {
    return Text(
      widget.team.name,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: teamColor, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildScoreDisplay(BuildContext context, Color teamColor) {
    return Text(
      'Score: ',
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildStreakBadge(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.orange, Colors.amber]),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 8, spreadRadius: 1)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(' STREAK!', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionDisplay(BuildContext context, Color teamColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: teamColor, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Text(
        widget.question?.text ?? '? + ? = ?',
        style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: teamColor),
      ),
    );
  }

  Widget _buildInputDisplay(BuildContext context, Color teamColor) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: widget.showWrongFeedback ? AppTheme.incorrectColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.showWrongFeedback ? AppTheme.incorrectColor : teamColor, width: 2),
      ),
      child: Text(
        _inputValue.isEmpty ? '?' : _inputValue,
        style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }
}
