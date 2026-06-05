import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/colors.dart';

class PipePair {
  double x;
  double gapCenterY;
  double gapSize;
  bool scored;
  bool passed;
  double oscillateOffset;
  double oscillateSpeed;
  bool oscillates;

  PipePair({
    required this.x,
    required this.gapCenterY,
    required this.gapSize,
    this.scored = false,
    this.passed = false,
    this.oscillateOffset = 0,
    this.oscillateSpeed = 0,
    this.oscillates = false,
  });

  double get currentGapCenterY {
    if (!oscillates) return gapCenterY;
    return gapCenterY + sin(oscillateOffset) * 30;
  }

  Rect get topPipeRect => Rect.fromLTWH(
        x,
        0,
        GameConstants.pipeWidth,
        currentGapCenterY - gapSize / 2,
      );

  Rect get bottomPipeRect => Rect.fromLTWH(
        x,
        currentGapCenterY + gapSize / 2,
        GameConstants.pipeWidth,
        2000,
      );

  Rect get topCapRect => Rect.fromLTWH(
        x - 4,
        currentGapCenterY - gapSize / 2 - 20,
        GameConstants.pipeWidth + 8,
        20,
      );

  Rect get bottomCapRect => Rect.fromLTWH(
        x - 4,
        currentGapCenterY + gapSize / 2,
        GameConstants.pipeWidth + 8,
        20,
      );

  bool collidesWithBird(Rect birdRect) {
    final adjustedBird = birdRect.deflate(2);
    return adjustedBird.overlaps(topPipeRect) ||
        adjustedBird.overlaps(bottomPipeRect) ||
        adjustedBird.overlaps(topCapRect) ||
        adjustedBird.overlaps(bottomCapRect);
  }

  void update(double speed) {
    x -= speed;
    if (oscillates) {
      oscillateOffset += oscillateSpeed;
    }
  }

  bool get isOffScreen => x + GameConstants.pipeWidth < -20;

  void paint(Canvas canvas, Size size) {
    _drawPipe(canvas, topPipeRect);
    _drawPipe(canvas, bottomPipeRect);
    _drawCap(canvas, topCapRect);
    _drawCap(canvas, bottomCapRect);
  }

  void _drawPipe(Canvas canvas, Rect rect) {
    final bodyGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: const [
        GameColors.pipeDark,
        GameColors.pipeBody,
        GameColors.pipeLight,
        GameColors.pipeBody,
        GameColors.pipeDark,
      ],
      stops: const [0.0, 0.15, 0.4, 0.7, 1.0],
    );

    final bodyPaint = Paint()..shader = bodyGradient.createShader(rect);
    canvas.drawRect(rect, bodyPaint);

    final linePaint = Paint()
      ..color = GameColors.pipeHighlight.withOpacity(0.3)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.3, rect.top),
      Offset(rect.left + rect.width * 0.3, rect.bottom),
      linePaint,
    );
  }

  void _drawCap(Canvas canvas, Rect rect) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(rrect.shift(const Offset(2, 2)), shadowPaint);

    final capGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: const [
        GameColors.pipeDark,
        GameColors.pipeCap,
        GameColors.pipeCapLight,
        GameColors.pipeCap,
        GameColors.pipeDark,
      ],
      stops: const [0.0, 0.15, 0.4, 0.7, 1.0],
    );

    final capPaint = Paint()..shader = capGradient.createShader(rect);
    canvas.drawRRect(rrect, capPaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(rect.left + 4, rect.top + 2),
      Offset(rect.right - 4, rect.top + 2),
      highlightPaint,
    );

    final borderPaint = Paint()
      ..color = GameColors.pipeDark.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect, borderPaint);
  }
}

class PipeManager {
  final List<PipePair> pipes = [];
  final Random _random = Random();

  void reset(double screenWidth) {
    pipes.clear();
  }

  void spawnPipe(double screenWidth, double screenHeight, double gapSize,
      double spawnDistance, int score) {
    if (pipes.isEmpty || (screenWidth + 50) - pipes.last.x >= spawnDistance) {
      double minY = gapSize / 2 + 50;
      double maxY = screenHeight - GameConstants.groundHeight - gapSize / 2 - 50;

      if (minY >= maxY) {
        minY = gapSize / 2 + 20;
        maxY = screenHeight - GameConstants.groundHeight - gapSize / 2 - 20;
      }

      double gapCenterY = minY + _random.nextDouble() * (maxY - minY);

      bool shouldOscillate = score > 10 && _random.nextDouble() < 0.3;

      pipes.add(PipePair(
        x: screenWidth + 50,
        gapCenterY: gapCenterY,
        gapSize: gapSize,
        oscillates: shouldOscillate,
        oscillateSpeed: 0.03 + _random.nextDouble() * 0.02,
      ));
    }
  }

  void update(double speed) {
    for (var pipe in pipes) {
      pipe.update(speed);
    }
    pipes.removeWhere((pipe) => pipe.isOffScreen);
  }

  bool checkCollision(Rect birdRect) {
    for (var pipe in pipes) {
      if (pipe.collidesWithBird(birdRect)) {
        return true;
      }
    }
    return false;
  }

  int checkScore(double birdX) {
    int scored = 0;
    for (var pipe in pipes) {
      if (!pipe.scored && pipe.x + GameConstants.pipeWidth < birdX) {
        pipe.scored = true;
        scored++;
      }
    }
    return scored;
  }

  void paint(Canvas canvas, Size size) {
    for (var pipe in pipes) {
      pipe.paint(canvas, size);
    }
  }
}