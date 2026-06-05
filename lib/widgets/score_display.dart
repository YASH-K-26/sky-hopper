import 'package:flutter/material.dart';

import '../utils/colors.dart';



class ScoreDisplay extends StatelessWidget {

  final int score;

  final double flash;



  const ScoreDisplay({

    super.key,

    required this.score,

    this.flash = 0,

  });



  @override

  Widget build(BuildContext context) {

    return Positioned(

      top: MediaQuery.of(context).padding.top + 15,

      left: 0,

      right: 0,

      child: Center(

        child: AnimatedScale(

          scale: flash > 0 ? 1.3 : 1.0,

          duration: const Duration(milliseconds: 150),

          child: Text(

            '$score',

            style: TextStyle(

              fontSize: 72,

              fontWeight: FontWeight.w900,

              color: flash > 0

                  ? Color.lerp(GameColors.scoreText, const Color(0xFFFFD54F), flash)

                  : GameColors.scoreText,

              shadows: const [

                Shadow(

                  offset: Offset(2, 2),

                  blurRadius: 6,

                  color: GameColors.scoreShadow,

                ),

                Shadow(

                  offset: Offset(-1, -1),

                  blurRadius: 4,

                  color: GameColors.scoreShadow,

                ),

              ],

              letterSpacing: 4,

            ),

          ),

        ),

      ),

    );

  }

}