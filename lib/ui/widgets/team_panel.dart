import 'package:flutter/material.dart';
import '../../domain/models/team.dart';
import '../../domain/models/question.dart';
import '../../app/theme.dart';
import 'keypad.dart';

class TeamPanel extends StatefulWidget {
  final Team team;
  final Question? question;
  final bool isTeamA;
  final Function(int) onSubmit;

  const TeamPanel({
    super.key,
    required this.team,
    required this.question,
    required this.isTeamA,
    required this.onSubmit,
  });

  @override
  State<TeamPanel> createState() => _TeamPanelState();
}

class _TeamPanelState extends State<TeamPanel> {
  String _inputValue = '';
  bool? _lastAnswerCorrect;

  void _onKeyPressed(String key) {
    setState(() {
      _lastAnswerCorrect = null;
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

    return Container(
      decoration: BoxDecoration(
        color: _lastAnswerCorrect == true
            ? AppTheme.correctColor.withOpacity(0.1)
            : _lastAnswerCorrect == false
                ? AppTheme.incorrectColor.withOpacity(0.1)
                : teamColor.withOpacity(0.05),
        border: Border.all(color: teamColor, width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            widget.team.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: teamColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Score: ',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (widget.team.streak > 0)
            Text(
              ' streak!',
              style: TextStyle(color: Colors.orange[700], fontWeight: FontWeight.bold),
            ),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Text(
                widget.question?.text ?? '? + ? = ?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: teamColor, width: 2),
            ),
            child: Text(
              _inputValue.isEmpty ? '?' : _inputValue,
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Keypad(onKeyPressed: _onKeyPressed),
        ],
      ),
    );
  }
}
