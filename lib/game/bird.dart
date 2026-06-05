import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/constants.dart';

import '../utils/colors.dart';



class Bird {

  double x;

  double y;

  double velocity;

  double rotation;

  double wingAngle;

  double _wingDirection;

  int skinIndex;

  bool isAlive;

  List<Offset> trail;

  static const int maxTrailLength = 8;



  Bird({

    required this.x,

    required this.y,

    this.velocity = 0,

    this.rotation = 0,

    this.wingAngle = 0,

    this.skinIndex = 0,

    this.isAlive = true,

  })  : _wingDirection = 1,

        trail = [];



  static final List<List<Color>> skins = [

    [GameColors.birdBody, GameColors.birdWing, GameColors.birdBeak],

    [const Color(0xFF4FC3F7), const Color(0xFF0288D1), const Color(0xFFFF7043)],

    [const Color(0xFFEF5350), const Color(0xFFC62828), const Color(0xFFFFD54F)],

    [const Color(0xFFAB47BC), const Color(0xFF7B1FA2), const Color(0xFFFFD54F)],

    [const Color(0xFF66BB6A), const Color(0xFF2E7D32), const Color(0xFFFFA726)],

  ];



  Color get bodyColor => skins[skinIndex % skins.length][0];

  Color get wingColor => skins[skinIndex % skins.length][1];

  Color get beakColor => skins[skinIndex % skins.length][2];



  Rect get hitBox => Rect.fromCenter(

        center: Offset(x, y),

        width: GameConstants.birdSize * 0.75,

        height: GameConstants.birdSize * 0.65,

      );



  void flap() {

    if (!isAlive) return;

    velocity = GameConstants.flapStrength;

    wingAngle = -0.6;

  }



  void update(double gravity) {

    if (!isAlive) {

      velocity += gravity * 1.5;

      velocity = velocity.clamp(-GameConstants.maxVelocity, GameConstants.maxVelocity * 1.5);

      y += velocity;

      rotation = pi / 2;

      return;

    }



    velocity += gravity;

    velocity = velocity.clamp(-GameConstants.maxVelocity, GameConstants.maxVelocity);

    y += velocity;



    // Rotation based on velocity

    double targetRotation = (velocity / GameConstants.maxVelocity) * (pi / 3);

    targetRotation = targetRotation.clamp(-pi / 5, pi / 2.5);

    rotation += (targetRotation - rotation) * 0.12;



    // Wing animation

    _wingDirection = velocity < 0 ? -1 : 1;

    wingAngle += 0.3 * _wingDirection;

    wingAngle = wingAngle.clamp(-0.6, 0.4);



    // Trail

    trail.add(Offset(x, y));

    if (trail.length > maxTrailLength) {

      trail.removeAt(0);

    }

  }



  void reset(double startY) {

    y = startY;

    velocity = 0;

    rotation = 0;

    wingAngle = 0;

    isAlive = true;

    trail.clear();

  }



  void die() {

    isAlive = false;

  }



  void paint(Canvas canvas, Size size) {

    canvas.save();

    canvas.translate(x, y);

    canvas.rotate(rotation);



    final double s = GameConstants.birdSize;



    // Trail

    if (isAlive) {

      for (int i = 0; i < trail.length; i++) {

        double opacity = (i / trail.length) * 0.3;

        double trailSize = (i / trail.length) * s * 0.3;

        canvas.save();

        canvas.translate(-(x - trail[i].dx), -(y - trail[i].dy));

        final trailPaint = Paint()

          ..color = bodyColor.withOpacity(opacity)

          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset.zero, trailSize, trailPaint);

        canvas.restore();

      }

    }



    // Body shadow

    final shadowPaint = Paint()

      ..color = Colors.black.withOpacity(0.15)

      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawOval(

      Rect.fromCenter(center: const Offset(2, 3), width: s * 0.9, height: s * 0.7),

      shadowPaint,

    );



    // Body

    final bodyPaint = Paint()..color = bodyColor;

    canvas.drawOval(

      Rect.fromCenter(center: Offset.zero, width: s * 0.9, height: s * 0.7),

      bodyPaint,

    );



    // Body highlight

    final highlightPaint = Paint()

      ..shader = RadialGradient(

        center: const Alignment(-0.3, -0.4),

        radius: 0.8,

        colors: [

          Colors.white.withOpacity(0.4),

          Colors.transparent,

        ],

      ).createShader(

        Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.8),

      );

    canvas.drawOval(

      Rect.fromCenter(center: Offset.zero, width: s * 0.85, height: s * 0.65),

      highlightPaint,

    );



    // Wing

    canvas.save();

    canvas.translate(-s * 0.05, s * 0.05);

    canvas.rotate(wingAngle);

    final wingPaint = Paint()..color = wingColor;

    final wingPath = Path()

      ..moveTo(0, 0)

      ..quadraticBezierTo(-s * 0.35, -s * 0.15, -s * 0.25, s * 0.2)

      ..quadraticBezierTo(-s * 0.1, s * 0.15, 0, 0);

    canvas.drawPath(wingPath, wingPaint);

    canvas.restore();



    // Eye white

    final eyeWhitePaint = Paint()..color = GameColors.birdEyeWhite;

    canvas.drawCircle(Offset(s * 0.18, -s * 0.1), s * 0.14, eyeWhitePaint);



    // Eye pupil

    final eyePaint = Paint()..color = GameColors.birdEye;

    double pupilOffsetX = isAlive ? s * 0.03 : 0;

    canvas.drawCircle(

      Offset(s * 0.22 + pupilOffsetX, -s * 0.1),

      s * 0.07,

      eyePaint,

    );



    // Eye shine

    final shinePaint = Paint()..color = Colors.white;

    canvas.drawCircle(Offset(s * 0.24 + pupilOffsetX, -s * 0.13), s * 0.025, shinePaint);



    // Dead eyes

    if (!isAlive) {

      final xPaint = Paint()

        ..color = GameColors.birdEye

        ..strokeWidth = 2.0

        ..style = PaintingStyle.stroke

        ..strokeCap = StrokeCap.round;

      canvas.drawLine(

        Offset(s * 0.14, -s * 0.14),

        Offset(s * 0.24, -s * 0.06),

        xPaint,

      );

      canvas.drawLine(

        Offset(s * 0.24, -s * 0.14),

        Offset(s * 0.14, -s * 0.06),

        xPaint,

      );

    }



    // Beak

    final beakPaint = Paint()..color = beakColor;

    final beakPath = Path()

      ..moveTo(s * 0.3, -s * 0.02)

      ..lineTo(s * 0.5, s * 0.04)

      ..lineTo(s * 0.3, s * 0.1)

      ..close();

    canvas.drawPath(beakPath, beakPaint);



    // Tail feathers

    final tailPaint = Paint()..color = wingColor;

    final tailPath = Path()

      ..moveTo(-s * 0.4, -s * 0.05)

      ..lineTo(-s * 0.55, -s * 0.15)

      ..lineTo(-s * 0.42, 0)

      ..lineTo(-s * 0.55, s * 0.05)

      ..lineTo(-s * 0.4, s * 0.05)

      ..close();

    canvas.drawPath(tailPath, tailPaint);



    canvas.restore();

  }

}