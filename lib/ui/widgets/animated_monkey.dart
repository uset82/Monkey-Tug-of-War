import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A single animated monkey character for the tug-of-war game.
/// Drawn with CustomPaint at a large size for detailed cartoon look.
class AnimatedMonkey extends StatefulWidget {
  final bool isTeamA;
  final int position; // 0 = back, 1 = front
  final int score;
  final bool isPulling;
  final bool isWinning;
  final bool isLosing;

  const AnimatedMonkey({
    super.key,
    required this.isTeamA,
    required this.position,
    required this.score,
    this.isPulling = false,
    this.isWinning = false,
    this.isLosing = false,
  });

  @override
  State<AnimatedMonkey> createState() => _AnimatedMonkeyState();
}

class _AnimatedMonkeyState extends State<AnimatedMonkey>
    with TickerProviderStateMixin {
  late AnimationController _pullController;
  late AnimationController _celebrateController;
  late AnimationController _idleController;
  late Animation<double> _pullAnim;
  late Animation<double> _celebrateAnim;
  late Animation<double> _idleAnim;

  @override
  void initState() {
    super.initState();

    _pullController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _pullAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pullController, curve: Curves.easeInOut),
    );

    _celebrateController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _celebrateAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _celebrateController, curve: Curves.bounceOut),
    );

    _idleController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);
    _idleAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedMonkey oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulling && !oldWidget.isPulling) {
      _pullController.repeat(reverse: true);
    } else if (!widget.isPulling && oldWidget.isPulling) {
      _pullController.stop();
      _pullController.reset();
    }
    if (widget.isWinning && !oldWidget.isWinning) {
      _celebrateController.forward(from: 0).then((_) {
        if (mounted) _celebrateController.reverse();
      });
    }
  }

  @override
  void dispose() {
    _pullController.dispose();
    _celebrateController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pullAnim, _celebrateAnim, _idleAnim]),
      builder: (context, child) {
        final bounceY = _celebrateAnim.value * -12;
        final swayX = widget.isPulling
            ? math.sin(_pullAnim.value * math.pi * 2) * 3
            : 0.0;
        final breatheY = math.sin(_idleAnim.value * math.pi) * 1.5;
        final leanAngle = widget.isPulling
            ? math.sin(_pullAnim.value * math.pi * 2) * 0.06
            : 0.0;

        return Transform.translate(
          offset: Offset(swayX, bounceY + breatheY),
          child: Transform.rotate(
            angle: leanAngle,
            alignment: Alignment.bottomCenter,
            child: CustomPaint(
              size: const Size(100, 140),
              painter: _MonkeyBodyPainter(
                isTeamA: widget.isTeamA,
                isPulling: widget.isPulling,
                isWinning: widget.isWinning,
                isLosing: widget.isLosing,
                pullT: _pullAnim.value,
                idleT: _idleAnim.value,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// The big, detailed monkey painter
// ─────────────────────────────────────────────────────────
class _MonkeyBodyPainter extends CustomPainter {
  final bool isTeamA;
  final bool isPulling;
  final bool isWinning;
  final bool isLosing;
  final double pullT;
  final double idleT;

  _MonkeyBodyPainter({
    required this.isTeamA,
    required this.isPulling,
    required this.isWinning,
    required this.isLosing,
    required this.pullT,
    required this.idleT,
  });

  // ── colour palette ──
  static const _fur        = Color(0xFF9B7032);
  static const _furDark     = Color(0xFF6D4C1A);
  static const _skin        = Color(0xFFEDCDA0);
  static const _skinDark    = Color(0xFFD4AA70);
  static const _outline     = Color(0xFF3A2510);

  Color get _shirt   => isTeamA ? const Color(0xFF4488CC) : const Color(0xFFCC4444);
  Color get _shirtLt => isTeamA ? const Color(0xFF6BB0EE) : const Color(0xFFEE6666);
  Color get _shirtDk => isTeamA ? const Color(0xFF2A5F99) : const Color(0xFF992A2A);
  Color get _hat     => isTeamA ? const Color(0xFF2A5F99) : const Color(0xFF992A2A);
  Color get _hatBand => isTeamA ? const Color(0xFF1A3D66) : const Color(0xFF661A1A);

  Paint get _oPaint => Paint()
    ..color = _outline
    ..strokeWidth = 2.2
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // Coordinate system: monkey faces RIGHT (toward rope).
    // MonkeyTeam widget mirrors Team B.
    final w = size.width;
    final h = size.height;

    // Reference points
    final hipY = h * 0.68;
    final chestY = h * 0.48;
    final headCy = h * 0.26;
    final cx = w * 0.42; // body center, slightly left so arms extend right

    _drawTail(canvas, cx, hipY, w, h);
    _drawLegs(canvas, cx, hipY, w, h);
    _drawBody(canvas, cx, chestY, hipY, w, h);
    _drawArmBack(canvas, cx, chestY, w, h);
    _drawHead(canvas, cx, headCy, w, h);
    _drawHat(canvas, cx, headCy, w, h);
    _drawArmFront(canvas, cx, chestY, w, h);

    if (isLosing && isPulling) {
      _drawSweat(canvas, cx, headCy);
    }
  }

  // ── TAIL ──
  void _drawTail(Canvas canvas, double cx, double hipY, double w, double h) {
    final wag = isPulling
        ? math.sin(pullT * math.pi * 3) * 10
        : math.sin(idleT * math.pi) * 5;

    final tailP = Path()
      ..moveTo(cx - 8, hipY + 10)
      ..cubicTo(
        cx - 35, hipY + 15 + wag,
        cx - 45, hipY - 10 + wag * 0.5,
        cx - 32, hipY - 28 + wag * 0.3,
      );

    canvas.drawPath(tailP, Paint()
      ..color = _outline
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
    canvas.drawPath(tailP, Paint()
      ..color = _furDark
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  // ── LEGS ──
  void _drawLegs(Canvas canvas, double cx, double hipY, double w, double h) {
    final slide = isPulling ? math.sin(pullT * math.pi) * 4 : 0.0;
    final footY = h * 0.92;

    // Left leg
    _drawLimb(canvas, cx - 14 - slide, hipY + 5, cx - 20 - slide * 1.2, footY, 14, _fur);
    // Left foot
    _drawFoot(canvas, cx - 22 - slide * 1.2, footY);

    // Right leg
    _drawLimb(canvas, cx + 6 + slide, hipY + 5, cx + 12 + slide * 1.2, footY, 14, _fur);
    // Right foot
    _drawFoot(canvas, cx + 10 + slide * 1.2, footY);
  }

  void _drawFoot(Canvas canvas, double fx, double fy) {
    final footPath = Path();
    footPath.addOval(Rect.fromCenter(center: Offset(fx, fy), width: 22, height: 10));
    canvas.drawPath(footPath, Paint()..color = _furDark);
    canvas.drawPath(footPath, _oPaint);
    // Toes
    for (int i = -1; i <= 1; i++) {
      canvas.drawCircle(Offset(fx + i * 5, fy - 2), 2.5, Paint()..color = _skinDark);
    }
  }

  // ── BODY / SHIRT ──
  void _drawBody(Canvas canvas, double cx, double chestY, double hipY, double w, double h) {
    // Torso - rounded rectangle for the shirt
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - 24, chestY - 5, cx + 24, hipY + 8),
      const Radius.circular(14),
    );
    canvas.drawRRect(bodyRect, Paint()..color = _shirt);
    canvas.drawRRect(bodyRect, _oPaint);

    // Shirt pattern marks (like ethnic/batik pattern from reference)
    final rng = math.Random(isTeamA ? 42 : 99);
    final patPaint = Paint()
      ..color = _shirtLt.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 12; i++) {
      final px = cx - 16 + rng.nextDouble() * 32;
      final py = chestY + 5 + rng.nextDouble() * (hipY - chestY - 2);
      if (rng.nextBool()) {
        canvas.drawLine(Offset(px, py), Offset(px + 4, py - 3), patPaint);
      } else {
        canvas.drawCircle(Offset(px, py), 2, patPaint);
      }
    }

    // Collar V-neck
    final collarPaint = Paint()
      ..color = _shirtDk
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - 10, chestY - 2), Offset(cx, chestY + 10), collarPaint);
    canvas.drawLine(Offset(cx + 10, chestY - 2), Offset(cx, chestY + 10), collarPaint);

    // Belly visible at collar
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, chestY + 6), width: 14, height: 10),
      Paint()..color = _skin,
    );
  }

  // ── BACK ARM (behind body) ──
  void _drawArmBack(Canvas canvas, double cx, double chestY, double w, double h) {
    final pullOff = isPulling ? math.sin(pullT * math.pi * 2) * 8 : 0.0;
    final shoulderX = cx + 18;
    final shoulderY = chestY + 8;
    final handX = w * 0.92 + pullOff;
    final handY = chestY + 15;
    final elbowX = cx + 40 + pullOff * 0.5;
    final elbowY = chestY + 20;

    // Shirt sleeve
    _drawLimb(canvas, shoulderX, shoulderY, elbowX, elbowY, 14, _shirt);
    // Fur forearm
    _drawLimb(canvas, elbowX, elbowY, handX, handY, 11, _fur);
    // Hand
    _drawHand(canvas, handX, handY);
  }

  // ── FRONT ARM (in front of body) ──
  void _drawArmFront(Canvas canvas, double cx, double chestY, double w, double h) {
    final pullOff = isPulling ? math.sin(pullT * math.pi * 2) * 8 : 0.0;
    final shoulderX = cx + 20;
    final shoulderY = chestY + 2;
    final handX = w * 0.95 + pullOff;
    final handY = chestY + 8;
    final elbowX = cx + 45 + pullOff * 0.5;
    final elbowY = chestY + 12;

    // Shirt sleeve
    _drawLimb(canvas, shoulderX, shoulderY, elbowX, elbowY, 13, _shirt);
    // Fur forearm
    _drawLimb(canvas, elbowX, elbowY, handX, handY, 10, _fur);
    // Hand
    _drawHand(canvas, handX, handY);
  }

  void _drawHand(Canvas canvas, double hx, double hy) {
    // Fist gripping rope
    canvas.drawCircle(Offset(hx, hy), 7, Paint()..color = _outline);
    canvas.drawCircle(Offset(hx, hy), 6, Paint()..color = _skin);
    // Finger lines
    final fp = Paint()
      ..color = _skinDark
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawArc(Rect.fromCircle(center: Offset(hx, hy), radius: 4),
        -0.5, 1.0, false, fp);
    canvas.drawArc(Rect.fromCircle(center: Offset(hx, hy), radius: 5),
        0.5, 1.2, false, fp);
  }

  void _drawLimb(Canvas canvas, double x1, double y1, double x2, double y2,
      double width, Color color) {
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2),
        Paint()..color = _outline..strokeWidth = width + 2..strokeCap = StrokeCap.round);
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2),
        Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round);
  }

  // ── HEAD ──
  void _drawHead(Canvas canvas, double cx, double headCy, double w, double h) {
    final headR = 28.0;

    // Ears (behind head)
    _drawEar(canvas, cx - 28, headCy + 2);
    _drawEar(canvas, cx + 28, headCy + 2);

    // Main head circle
    canvas.drawCircle(Offset(cx, headCy), headR + 1, Paint()..color = _outline);
    canvas.drawCircle(Offset(cx, headCy), headR, Paint()..color = _fur);

    // Face patch (lighter oval)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, headCy + 6), width: 34, height: 30),
      Paint()..color = _skin,
    );

    // Muzzle bump
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, headCy + 12), width: 20, height: 14),
      Paint()..color = _skinDark.withOpacity(0.3),
    );

    // Eyes
    _drawEyes(canvas, cx, headCy);

    // Brows
    _drawBrows(canvas, cx, headCy);

    // Nose
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, headCy + 8), width: 12, height: 8),
      Paint()..color = const Color(0xFF5D3A1A),
    );
    canvas.drawCircle(Offset(cx - 3, headCy + 9), 1.5, Paint()..color = _outline);
    canvas.drawCircle(Offset(cx + 3, headCy + 9), 1.5, Paint()..color = _outline);

    // Mouth
    _drawMouth(canvas, cx, headCy);
  }

  void _drawEar(Canvas canvas, double ex, double ey) {
    canvas.drawCircle(Offset(ex, ey), 13, Paint()..color = _outline);
    canvas.drawCircle(Offset(ex, ey), 12, Paint()..color = _fur);
    canvas.drawCircle(Offset(ex, ey), 7, Paint()..color = _skin);
  }

  void _drawEyes(Canvas canvas, double cx, double cy) {
    // White
    for (final dx in [-10.0, 10.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + dx, cy - 2), width: 14, height: 16),
        Paint()..color = Colors.white,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + dx, cy - 2), width: 14, height: 16),
        _oPaint..strokeWidth = 1.5,
      );
    }

    // Pupils
    final pupilDx = 2.0; // looking toward rope (right)
    final pupilDy = isLosing ? 1.0 : 0.0;
    for (final dx in [-10.0, 10.0]) {
      canvas.drawCircle(
        Offset(cx + dx + pupilDx, cy - 2 + pupilDy),
        4.5,
        Paint()..color = _outline,
      );
      // Shine
      canvas.drawCircle(
        Offset(cx + dx + pupilDx - 1.5, cy - 4 + pupilDy),
        1.8,
        Paint()..color = Colors.white.withOpacity(0.85),
      );
    }
  }

  void _drawBrows(Canvas canvas, double cx, double cy) {
    final browP = Paint()
      ..color = _furDark
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (isLosing || (isPulling && !isWinning)) {
      // Angry / strained — furrowed inward
      canvas.drawLine(Offset(cx - 17, cy - 12), Offset(cx - 6, cy - 9), browP);
      canvas.drawLine(Offset(cx + 17, cy - 12), Offset(cx + 6, cy - 9), browP);
    } else if (isWinning) {
      // Happy — arched up
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx - 10, cy - 14), width: 14, height: 8),
        math.pi, math.pi, false, browP);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + 10, cy - 14), width: 14, height: 8),
        math.pi, math.pi, false, browP);
    } else {
      // Neutral
      canvas.drawLine(Offset(cx - 16, cy - 12), Offset(cx - 5, cy - 12), browP);
      canvas.drawLine(Offset(cx + 16, cy - 12), Offset(cx + 5, cy - 12), browP);
    }
  }

  void _drawMouth(Canvas canvas, double cx, double cy) {
    final mouthY = cy + 17;

    if (isWinning) {
      // BIG open smile
      final bg = Paint()..color = const Color(0xFF4A2010);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, mouthY), width: 24, height: 16),
        0.05, math.pi - 0.1, true, bg,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, mouthY), width: 24, height: 16),
        0.05, math.pi - 0.1, false, _oPaint..strokeWidth = 2,
      );
      // Teeth
      canvas.drawRect(
        Rect.fromLTWH(cx - 8, mouthY, 16, 5),
        Paint()..color = Colors.white,
      );
      // Tooth lines
      for (final tx in [-4.0, 0.0, 4.0]) {
        canvas.drawLine(Offset(cx + tx, mouthY), Offset(cx + tx, mouthY + 5),
            Paint()..color = const Color(0xFFDDDDDD)..strokeWidth = 0.5);
      }
    } else if (isLosing) {
      // Gritted teeth grimace
      final bg = Paint()..color = const Color(0xFF4A2010);
      final rect = Rect.fromCenter(center: Offset(cx, mouthY), width: 26, height: 12);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), bg);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), _oPaint..strokeWidth = 2);
      // Teeth grid
      for (double tx = cx - 10; tx <= cx + 10; tx += 5) {
        canvas.drawRect(Rect.fromLTWH(tx, mouthY - 4, 4, 4), Paint()..color = Colors.white);
        canvas.drawRect(Rect.fromLTWH(tx, mouthY, 4, 4), Paint()..color = Colors.white);
      }
      canvas.drawLine(Offset(cx - 12, mouthY), Offset(cx + 12, mouthY),
          Paint()..color = const Color(0xFFBBBBBB)..strokeWidth = 0.8);
    } else if (isPulling) {
      // Effort — small open oval
      final bg = Paint()..color = const Color(0xFF4A2010);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, mouthY), width: 14, height: 10), bg);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, mouthY), width: 14, height: 10), _oPaint..strokeWidth = 2);
      // Teeth row
      canvas.drawRect(Rect.fromLTWH(cx - 5, mouthY - 3, 10, 3), Paint()..color = Colors.white);
    } else {
      // Neutral smile
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, mouthY - 2), width: 14, height: 10),
        0.1, math.pi - 0.2, false,
        Paint()..color = _outline..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round,
      );
    }
  }

  // ── HAT / FEZ ──
  void _drawHat(Canvas canvas, double cx, double headCy, double w, double h) {
    final hatTop = headCy - 42;
    final hatBottom = headCy - 18;

    // Fez body (trapezoid)
    final fez = Path()
      ..moveTo(cx - 16, hatBottom)
      ..lineTo(cx - 12, hatTop + 4)
      ..lineTo(cx + 12, hatTop + 4)
      ..lineTo(cx + 16, hatBottom)
      ..close();
    canvas.drawPath(fez, Paint()..color = _hat);
    canvas.drawPath(fez, _oPaint..strokeWidth = 2);

    // Hat flat top
    canvas.drawLine(Offset(cx - 12, hatTop + 4), Offset(cx + 12, hatTop + 4),
        Paint()..color = _hat..strokeWidth = 3);

    // Band
    canvas.drawLine(Offset(cx - 16, hatBottom - 1), Offset(cx + 16, hatBottom - 1),
        Paint()..color = _hatBand..strokeWidth = 4);

    // Tassel
    final tasselWag = isPulling
        ? math.sin(pullT * math.pi * 3) * 8
        : math.sin(idleT * math.pi) * 4;
    canvas.drawLine(
      Offset(cx, hatTop + 4),
      Offset(cx + tasselWag, hatTop - 6),
      Paint()..color = _hatBand..strokeWidth = 2..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(cx + tasselWag, hatTop - 6), 3.5, Paint()..color = _hatBand);
  }

  // ── SWEAT ──
  void _drawSweat(Canvas canvas, double cx, double cy) {
    final sw = Paint()..color = Colors.lightBlue.withOpacity(0.6);
    final so = Paint()..color = Colors.lightBlue..strokeWidth = 1..style = PaintingStyle.stroke;
    final dy = pullT * 8;

    for (final off in [Offset(cx - 32, cy - 8 + dy), Offset(cx - 36, cy + 4 + dy * 0.6)]) {
      final drop = Path()
        ..moveTo(off.dx, off.dy - 4)
        ..quadraticBezierTo(off.dx - 4, off.dy + 1, off.dx, off.dy + 3)
        ..quadraticBezierTo(off.dx + 4, off.dy + 1, off.dx, off.dy - 4);
      canvas.drawPath(drop, sw);
      canvas.drawPath(drop, so);
    }
  }

  @override
  bool shouldRepaint(covariant _MonkeyBodyPainter old) {
    return old.isPulling != isPulling ||
        old.isWinning != isWinning ||
        old.isLosing != isLosing ||
        old.pullT != pullT ||
        old.idleT != idleT ||
        old.isTeamA != isTeamA;
  }
}

// ─────────────────────────────────────────────────────────
// MonkeyTeam: 2 monkeys side-by-side, Team B is mirrored
// ─────────────────────────────────────────────────────────
class MonkeyTeam extends StatelessWidget {
  final bool isTeamA;
  final int teamScore;
  final int opponentScore;
  final bool isPulling;

  const MonkeyTeam({
    super.key,
    required this.isTeamA,
    required this.teamScore,
    required this.opponentScore,
    this.isPulling = false,
  });

  @override
  Widget build(BuildContext context) {
    final isWinning = teamScore > opponentScore;
    final isLosing = teamScore < opponentScore;

    // Both monkeys face RIGHT by default.
    // Team A (left side) — we mirror the whole group so they face RIGHT toward rope.
    // Team B (right side) — we mirror so they face LEFT toward rope.
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Back monkey
        AnimatedMonkey(
          isTeamA: isTeamA,
          position: 0,
          score: teamScore,
          isPulling: isPulling,
          isWinning: isWinning && teamScore > opponentScore + 1,
          isLosing: isLosing && teamScore + 2 < opponentScore,
        ),
        // Front monkey (slightly overlapping)
        Transform.translate(
          offset: const Offset(-15, 0),
          child: AnimatedMonkey(
            isTeamA: isTeamA,
            position: 1,
            score: teamScore,
            isPulling: isPulling,
            isWinning: isWinning,
            isLosing: isLosing,
          ),
        ),
      ],
    );

    // Mirror for Team B (face left)
    if (!isTeamA) {
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..setEntry(0, 0, -1),
        child: child,
      );
    }

    return child;
  }
}
