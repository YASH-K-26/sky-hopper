import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/colors.dart';

import '../utils/constants.dart';



class Particle {

  double x;

  double y;

  double vx;

  double vy;

  double life;

  double maxLife;

  double size;

  Color color;

  double rotation;

  double rotationSpeed;



  Particle({

    required this.x,

    required this.y,

    required this.vx,

    required this.vy,

    required this.life,

    required this.size,

    required this.color,

    this.rotation = 0,

    this.rotationSpeed = 0,

  }) : maxLife = life;



  bool get isDead => life <= 0;



  double get opacity => (life / maxLife).clamp(0.0, 1.0);



  void update() {

    x += vx;

    y += vy;

    vy += 0.15;

    vx *= 0.98;

    life -= 1;

    rotation += rotationSpeed;

    size *= 0.98;

  }



  void paint(Canvas canvas) {

    if (isDead) return;

    canvas.save();

    canvas.translate(x, y);

    canvas.rotate(rotation);

    final paint = Paint()..color = color.withOpacity(opacity);

    canvas.drawRRect(

      RRect.fromRectAndRadius(

        Rect.fromCenter(center: Offset.zero, width: size, height: size),

        Radius.circular(size * 0.2),

      ),

      paint,

    );

    canvas.restore();

  }

}



class ParticleManager {

  final List<Particle> particles = [];

  final Random _random = Random();



  void emitScoreParticles(double x, double y) {

    for (int i = 0; i < 12; i++) {

      double angle = _random.nextDouble() * 2 * pi;

      double speed = 2 + _random.nextDouble() * 4;

      particles.add(Particle(

        x: x,

        y: y,

        vx: cos(angle) * speed,

        vy: sin(angle) * speed - 2,

        life: 30 + _random.nextDouble() * 20,

        size: 4 + _random.nextDouble() * 6,

        color: GameColors.particleColors[_random.nextInt(GameColors.particleColors.length)],

        rotationSpeed: (_random.nextDouble() - 0.5) * 0.3,

      ));

    }



    if (particles.length > GameConstants.maxParticles * 2) {

      particles.removeRange(0, particles.length - GameConstants.maxParticles);

    }

  }



  void emitDeathParticles(double x, double y) {

    for (int i = 0; i < 25; i++) {

      double angle = _random.nextDouble() * 2 * pi;

      double speed = 3 + _random.nextDouble() * 6;

      particles.add(Particle(

        x: x,

        y: y,

        vx: cos(angle) * speed,

        vy: sin(angle) * speed - 3,

        life: 40 + _random.nextDouble() * 30,

        size: 5 + _random.nextDouble() * 8,

        color: [

          const Color(0xFFFF5722),

          const Color(0xFFFFD54F),

          const Color(0xFFFF7043),

          Colors.white,

        ][_random.nextInt(4)],

        rotationSpeed: (_random.nextDouble() - 0.5) * 0.4,

      ));

    }

  }



  void update() {

    for (var particle in particles) {

      particle.update();

    }

    particles.removeWhere((p) => p.isDead);

  }



  void paint(Canvas canvas) {

    for (var particle in particles) {

      particle.paint(canvas);

    }

  }



  void clear() {

    particles.clear();

  }

}