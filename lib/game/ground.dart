import 'package:flutter/material.dart';

import '../utils/constants.dart';

import '../utils/colors.dart';



class Ground {

  double offset = 0;



  void update(double speed) {

    offset = (offset + speed) % 24;

  }



  void reset() {

    offset = 0;

  }



  void paint(Canvas canvas, Size size) {

    double groundY = size.height - GameConstants.groundHeight;



    // Grass strip

    final grassGradient = LinearGradient(

      begin: Alignment.topCenter,

      end: Alignment.bottomCenter,

      colors: [

        GameColors.groundGrass,

        GameColors.groundGrassDark,

      ],

    );

    final grassRect = Rect.fromLTWH(0, groundY, size.width, 12);

    final grassPaint = Paint()..shader = grassGradient.createShader(grassRect);

    canvas.drawRect(grassRect, grassPaint);



    // Grass blades

    final bladePaint = Paint()

      ..color = GameColors.groundGrass

      ..strokeWidth = 2

      ..strokeCap = StrokeCap.round;



    for (double x = -offset; x < size.width + 24; x += 12) {

      canvas.drawLine(

        Offset(x, groundY),

        Offset(x - 3, groundY - 8),

        bladePaint,

      );

      canvas.drawLine(

        Offset(x + 6, groundY),

        Offset(x + 9, groundY - 6),

        bladePaint,

      );

    }



    // Ground body

    final groundGradient = LinearGradient(

      begin: Alignment.topCenter,

      end: Alignment.bottomCenter,

      colors: [

        GameColors.groundTop,

        GameColors.groundBottom,

      ],

    );

    final groundRect = Rect.fromLTWH(0, groundY + 12, size.width, GameConstants.groundHeight - 12);

    final groundPaint = Paint()..shader = groundGradient.createShader(groundRect);

    canvas.drawRect(groundRect, groundPaint);



    // Dirt texture lines

    final dirtPaint = Paint()

      ..color = GameColors.groundBottom.withOpacity(0.3)

      ..strokeWidth = 1;



    for (double x = -offset * 2; x < size.width + 48; x += 24) {

      canvas.drawLine(

        Offset(x, groundY + 20),

        Offset(x + 12, groundY + 28),

        dirtPaint,

      );

    }

  }

}