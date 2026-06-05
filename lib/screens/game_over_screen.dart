import 'package:flutter/material.dart';

import '../game/difficulty.dart';

import '../utils/colors.dart';

import '../widgets/animated_button.dart';

import '../ads/ad_manager.dart';



class GameOverScreen extends StatefulWidget {

  final int score;

  final int highScore;

  final bool isNewHighScore;

  final DifficultyConfig difficulty;

  final VoidCallback onRestart;

  final VoidCallback onHome;



  const GameOverScreen({

    super.key,

    required this.score,

    required this.highScore,

    required this.isNewHighScore,

    required this.difficulty,

    required this.onRestart,

    required this.onHome,

  });



  @override

  State<GameOverScreen> createState() => _GameOverScreenState();

}



class _GameOverScreenState extends State<GameOverScreen>

    with TickerProviderStateMixin {

  late AnimationController _controller;

  late Animation<double> _scoreCountAnimation;

  int _displayScore = 0;



  @override

  void initState() {

    super.initState();

    _controller = AnimationController(

      duration: const Duration(milliseconds: 1200),

      vsync: this,

    );

    _scoreCountAnimation = Tween<double>(begin: 0, end: widget.score.toDouble())

        .animate(CurvedAnimation(

      parent: _controller,

      curve: Curves.easeOutCubic,

    ));

    _scoreCountAnimation.addListener(() {

      setState(() {

        _displayScore = _scoreCountAnimation.value.toInt();

      });

    });

    _controller.forward();

  }



  @override

  void dispose() {

    _controller.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    return Center(

      child: Material(

        color: Colors.transparent,

        child: Container(

          margin: const EdgeInsets.symmetric(horizontal: 30),

          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(

            gradient: LinearGradient(

              begin: Alignment.topCenter,

              end: Alignment.bottomCenter,

              colors: [

                const Color(0xFF1A237E).withOpacity(0.95),

                const Color(0xFF0D1B3E).withOpacity(0.95),

              ],

            ),

            borderRadius: BorderRadius.circular(24),

            border: Border.all(

              color: widget.isNewHighScore

                  ? const Color(0xFFFFD54F)

                  : Colors.white24,

              width: widget.isNewHighScore ? 2 : 1,

            ),

            boxShadow: [

              BoxShadow(

                color: Colors.black.withOpacity(0.5),

                blurRadius: 20,

                spreadRadius: 5,

              ),

              if (widget.isNewHighScore)

                BoxShadow(

                  color: const Color(0xFFFFD54F).withOpacity(0.2),

                  blurRadius: 30,

                  spreadRadius: 2,

                ),

            ],

          ),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              // Game Over title

              Text(

                widget.isNewHighScore ? '🏆 NEW RECORD!' : '💀 GAME OVER',

                style: TextStyle(

                  fontSize: widget.isNewHighScore ? 26 : 28,

                  fontWeight: FontWeight.w900,

                  color: widget.isNewHighScore

                      ? const Color(0xFFFFD54F)

                      : Colors.white,

                  letterSpacing: 2,

                  shadows: const [

                    Shadow(

                      offset: Offset(2, 2),

                      blurRadius: 4,

                      color: Colors.black38,

                    ),

                  ],

                ),

              ),



              const SizedBox(height: 20),



              // Score display

              Container(

                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(

                  color: Colors.black.withOpacity(0.3),

                  borderRadius: BorderRadius.circular(16),

                  border: Border.all(color: Colors.white12),

                ),

                child: Column(

                  children: [

                    Row(

                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                      children: [

                        _buildScoreColumn(

                          'SCORE',

                          '$_displayScore',

                          Colors.white,

                          36,

                        ),

                        Container(

                          width: 1,

                          height: 50,

                          color: Colors.white24,

                        ),

                        _buildScoreColumn(

                          'BEST',

                          '${widget.highScore}',

                          const Color(0xFFFFD54F),

                          28,

                        ),

                      ],

                    ),

                    const SizedBox(height: 10),

                    Container(

                      padding: const EdgeInsets.symmetric(

                        horizontal: 12,

                        vertical: 4,

                      ),

                      decoration: BoxDecoration(

                        color: widget.difficulty.color.withOpacity(0.2),

                        borderRadius: BorderRadius.circular(8),

                      ),

                      child: Text(

                        '${widget.difficulty.emoji} ${widget.difficulty.name}',

                        style: TextStyle(

                          color: widget.difficulty.color,

                          fontSize: 14,

                          fontWeight: FontWeight.w600,

                        ),

                      ),

                    ),

                  ],

                ),

              ),



              const SizedBox(height: 8),



              // Medal

              _buildMedal(),



              const SizedBox(height: 16),



              // Rewarded ad button

              if (AdManager.hasRewardedAd)

                Padding(

                  padding: const EdgeInsets.only(bottom: 12),

                  child: GestureDetector(

                    onTap: () {

                      AdManager.showRewardedAd(

                        onReward: (amount) {

                          // Could give extra lives or continue

                          ScaffoldMessenger.of(context).showSnackBar(

                            const SnackBar(

                              content: Text('Thanks for watching! 🎉'),

                              duration: Duration(seconds: 2),

                            ),

                          );

                        },

                      );

                    },

                    child: Container(

                      padding: const EdgeInsets.symmetric(

                        horizontal: 16,

                        vertical: 10,

                      ),

                      decoration: BoxDecoration(

                        color: Colors.amber.withOpacity(0.2),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(

                          color: Colors.amber.withOpacity(0.5),

                        ),

                      ),

                      child: const Row(

                        mainAxisSize: MainAxisSize.min,

                        children: [

                          Icon(Icons.play_circle_fill,

                              color: Colors.amber, size: 20),

                          SizedBox(width: 8),

                          Text(

                            'Watch Ad for Reward',

                            style: TextStyle(

                              color: Colors.amber,

                              fontSize: 13,

                              fontWeight: FontWeight.w600,

                            ),

                          ),

                        ],

                      ),

                    ),

                  ),

                ),



              // Buttons

              Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  AnimatedButton(

                    text: 'HOME',

                    icon: Icons.home_rounded,

                    color: GameColors.buttonPrimary,

                    width: 130,

                    height: 50,

                    fontSize: 15,

                    onPressed: widget.onHome,

                  ),

                  const SizedBox(width: 12),

                  AnimatedButton(

                    text: 'RETRY',

                    icon: Icons.replay_rounded,

                    color: GameColors.buttonSuccess,

                    width: 130,

                    height: 50,

                    fontSize: 15,

                    onPressed: widget.onRestart,

                  ),

                ],

              ),

            ],

          ),

        ),

      ),

    );

  }



  Widget _buildScoreColumn(

    String label,

    String value,

    Color color,

    double fontSize,

  ) {

    return Column(

      children: [

        Text(

          label,

          style: const TextStyle(

            color: Colors.white54,

            fontSize: 12,

            fontWeight: FontWeight.w600,

            letterSpacing: 2,

          ),

        ),

        const SizedBox(height: 4),

        Text(

          value,

          style: TextStyle(

            color: color,

            fontSize: fontSize,

            fontWeight: FontWeight.w900,

          ),

        ),

      ],

    );

  }



  Widget _buildMedal() {

    String medal;

    String medalText;



    if (widget.score >= 40) {

      medal = '🏆';

      medalText = 'LEGENDARY';

    } else if (widget.score >= 25) {

      medal = '🥇';

      medalText = 'GOLD';

    } else if (widget.score >= 15) {

      medal = '🥈';

      medalText = 'SILVER';

    } else if (widget.score >= 5) {

      medal = '🥉';

      medalText = 'BRONZE';

    } else {

      return const SizedBox.shrink();

    }



    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 4),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Text(medal, style: const TextStyle(fontSize: 28)),

          const SizedBox(width: 8),

          Text(

            medalText,

            style: const TextStyle(

              color: Color(0xFFFFD54F),

              fontSize: 14,

              fontWeight: FontWeight.w700,

              letterSpacing: 2,

            ),

          ),

        ],

      ),

    );

  }

}