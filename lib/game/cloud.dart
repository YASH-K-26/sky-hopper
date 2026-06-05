import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/colors.dart';



class Cloud {

  double x;

  double y;

  double speed;

  double scale;

  double opacity;



  Cloud({

    required this.x,

    required this.y,

    required this.speed,

    required this.scale,

    required this.opacity,

  });



  void update() {

    x -= speed;

  }



  bool get isOffScreen => x + 120 * scale < -20;



  void paint(Canvas canvas) {

    final paint = Paint()..color = GameColors.cloud.withOpacity(opacity);



    canvas.save();

    canvas.translate(x, y);

    canvas.scale(scale);



    // Main body

    canvas.drawOval(

      const Rect.fromLTWH(20, 15, 80, 35),

      paint,

    );

    canvas.drawOval(

      const Rect.fromLTWH(10, 25, 50, 25),

      paint,

    );

    canvas.drawOval(

      const Rect.fromLTWH(55, 5, 50, 35),

      paint,

    );

    canvas.drawOval(

      const Rect.fromLTWH(30, 8, 45, 30),

      paint,

    );



    canvas.restore();

  }

}



class CloudManager {

  final List<Cloud> clouds = [];

  final Random _random = Random();



  void init(double screenWidth, double screenHeight) {

    clouds.clear();

    for (int i = 0; i < 5; i++) {

      clouds.add(Cloud(

        x: _random.nextDouble() * screenWidth,

        y: 30 + _random.nextDouble() * (screenHeight * 0.35),

        speed: 0.3 + _random.nextDouble() * 0.5,

        scale: 0.5 + _random.nextDouble() * 0.7,

        opacity: 0.3 + _random.nextDouble() * 0.4,

      ));

    }

  }



  void update(double screenWidth, double screenHeight) {

    for (var cloud in clouds) {

      cloud.update();

    }



    clouds.removeWhere((cloud) => cloud.isOffScreen);



    if (clouds.length < 5 && _random.nextDouble() < 0.01) {

      clouds.add(Cloud(

        x: screenWidth + 20,

        y: 30 + _random.nextDouble() * (screenHeight * 0.35),

        speed: 0.3 + _random.nextDouble() * 0.5,

        scale: 0.5 + _random.nextDouble() * 0.7,

        opacity: 0.3 + _random.nextDouble() * 0.4,

      ));

    }

  }



  void paint(Canvas canvas) {

    for (var cloud in clouds) {

      cloud.paint(canvas);

    }

  }

}