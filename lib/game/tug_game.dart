import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class TugGame extends FlameGame {
  late RopeComponent ropeComponent;
  late CharacterComponent teamACharacter;
  late CharacterComponent teamBCharacter;
  
  double ropePosition = 0.0;
  bool isTeamACorrect = false;
  bool isTeamBCorrect = false;

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    ropeComponent = RopeComponent();
    teamACharacter = CharacterComponent(position: Vector2(50, 100), isTeamA: true);
    teamBCharacter = CharacterComponent(position: Vector2(size.x - 50, 100), isTeamA: false);
    
    add(teamACharacter);
    add(teamBCharacter);
    add(ropeComponent);
  }

  void updateRopePosition(double position) {
    ropePosition = position.clamp(-1.0, 1.0);
    ropeComponent.updatePosition(ropePosition);
    
    if (ropePosition > 0) {
      teamACharacter.pull(true);
      teamBCharacter.pull(false);
    } else if (ropePosition < 0) {
      teamACharacter.pull(false);
      teamBCharacter.pull(true);
    }
  }

  void onCorrectAnswer(bool isTeamA) {
    if (isTeamA) {
      isTeamACorrect = true;
      teamACharacter.celebrate();
    } else {
      isTeamBCorrect = true;
      teamBCharacter.celebrate();
    }
  }

  void onWrongAnswer(bool isTeamA) {
    if (isTeamA) {
      teamACharacter.fall();
    } else {
      teamBCharacter.fall();
    }
  }
}

class RopeComponent extends PositionComponent {
  double _position = 0.0;
  
  RopeComponent() : super(priority: 1);

  void updatePosition(double position) {
    _position = position;
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFF8B4513)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    // Draw rope line
    canvas.drawLine(
      const Offset(0, 100),
      Offset(size.x, 100),
      paint,
    );

    // Draw center marker
    final centerPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 4;
    
    final centerX = size.x / 2 + (_position * size.x / 4);
    canvas.drawLine(
      Offset(centerX, 80),
      Offset(centerX, 120),
      centerPaint,
    );
  }

  @override
  void onGameResize(Vector2 size) {
    this.size = size;
    super.onGameResize(size);
  }
}

class CharacterComponent extends PositionComponent {
  final bool isTeamA;
  bool _isPulling = false;
  double _pullOffset = 0.0;

  CharacterComponent({required Vector2 position, required this.isTeamA})
      : super(position: position, priority: 2);

  void pull(bool pulling) {
    _isPulling = pulling;
    _pullOffset = pulling ? (isTeamA ? 20 : -20) : 0;
  }

  void celebrate() {
    // Simple celebration animation
  }

  void fall() {
    // Simple fall animation
  }

  @override
  void render(Canvas canvas) {
    final color = isTeamA ? const Color(0xFF2196F3) : const Color(0xFFF44336);
    
    // Draw character body (simple circle)
    final bodyPaint = Paint()..color = color;
    canvas.drawCircle(Offset(0, 0), 30, bodyPaint);

    // Draw eyes
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = Colors.black;
    
    canvas.drawCircle(Offset(-10, -5), 8, eyePaint);
    canvas.drawCircle(Offset(10, -5), 8, eyePaint);
    canvas.drawCircle(Offset(-10, -5), 3, pupilPaint);
    canvas.drawCircle(Offset(10, -5), 3, pupilPaint);

    // Draw mouth
    final mouthPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, 10), radius: 10),
      0,
      3.14,
      false,
      mouthPaint,
    );
  }
}
