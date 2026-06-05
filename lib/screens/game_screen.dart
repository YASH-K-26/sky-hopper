import 'package:flutter/material.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../game/game_engine.dart';

import '../game/difficulty.dart';

import '../utils/colors.dart';

//import '../utils/constants.dart';

import '../widgets/score_display.dart';

import '../ads/ad_manager.dart';

import 'game_over_screen.dart';

import 'home_screen.dart';



class GameScreen extends StatefulWidget {

  final DifficultyConfig difficulty;

  final int birdSkin;



  const GameScreen({

    super.key,

    required this.difficulty,

    required this.birdSkin,

  });



  @override

  State<GameScreen> createState() => _GameScreenState();

}



class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {

  late GameEngine _engine;

  bool _showGameOver = false;

  bool _initialized = false;



  @override

  void initState() {

    super.initState();

    _engine = GameEngine();

    _engine.setDifficulty(widget.difficulty);

    _engine.setBirdSkin(widget.birdSkin);

    _engine.addListener(_onGameUpdate);

  }



  @override

  void dispose() {

    _engine.removeListener(_onGameUpdate);

    _engine.dispose();

    super.dispose();

  }



  void _onGameUpdate() {

    if (_engine.state == GameState.gameOver && !_showGameOver) {

      setState(() => _showGameOver = true);

      AdManager.onGameOver();



      Future.delayed(const Duration(milliseconds: 1000), () {

        if (mounted && _showGameOver) {

          _showGameOverDialog();

        }

      });

    }

    if (mounted) setState(() {});

  }



  void _showGameOverDialog() {

    showGeneralDialog(

      context: context,

      barrierDismissible: false,

      barrierColor: Colors.black54,

      transitionDuration: const Duration(milliseconds: 400),

      pageBuilder: (_, __, ___) {

        return GameOverScreen(

          score: _engine.score,

          highScore: _engine.highScore,

          isNewHighScore: _engine.isNewHighScore,

          difficulty: widget.difficulty,

          onRestart: () {

            Navigator.pop(context);

            setState(() {

              _showGameOver = false;

              _engine.resetToReady();

            });

          },

          onHome: () {

            Navigator.pop(context);

            Navigator.pushReplacement(

              context,

              MaterialPageRoute(builder: (_) => const HomeScreen()),

            );

          },

        );

      },

      transitionBuilder: (_, animation, __, child) {

        return SlideTransition(

          position: Tween<Offset>(

            begin: const Offset(0, 1),

            end: Offset.zero,

          ).animate(CurvedAnimation(

            parent: animation,

            curve: Curves.easeOutCubic,

          )),

          child: child,

        );

      },

    );

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      body: LayoutBuilder(

        builder: (context, constraints) {

          if (!_initialized) {

            _initialized = true;

            _engine.setScreenSize(

              Size(constraints.maxWidth, constraints.maxHeight),

            );

          }



          return GestureDetector(

            onTapDown: (_) => _engine.tap(),

            child: Stack(

              children: [

                // Game canvas

                CustomPaint(

                  painter: _GamePainter(engine: _engine),

                  size: Size(constraints.maxWidth, constraints.maxHeight),

                ),



                // Score

                if (_engine.state == GameState.playing)

                  ScoreDisplay(

                    score: _engine.score,

                    flash: _engine.scoreFlash,

                  ),



                // Ready overlay

                if (_engine.state == GameState.ready) _buildReadyOverlay(),



                // Difficulty indicator

                if (_engine.state == GameState.playing)

                  Positioned(

                    top: MediaQuery.of(context).padding.top + 8,

                    left: 16,

                    child: Container(

                      padding: const EdgeInsets.symmetric(

                        horizontal: 10,

                        vertical: 4,

                      ),

                      decoration: BoxDecoration(

                        color: widget.difficulty.color.withOpacity(0.3),

                        borderRadius: BorderRadius.circular(10),

                        border: Border.all(

                          color: widget.difficulty.color.withOpacity(0.5),

                        ),

                      ),

                      child: Text(

                        '${widget.difficulty.emoji} ${widget.difficulty.name}',

                        style: TextStyle(

                          color: widget.difficulty.color,

                          fontSize: 12,

                          fontWeight: FontWeight.w600,

                        ),

                      ),

                    ),

                  ),



                // Pause / Home button

                if (_engine.state == GameState.playing)

                  Positioned(

                    top: MediaQuery.of(context).padding.top + 8,

                    right: 16,

                    child: IconButton(

                      onPressed: () {

                        Navigator.pushReplacement(

                          context,

                          MaterialPageRoute(builder: (_) => const HomeScreen()),

                        );

                      },

                      icon: const Icon(

                        Icons.home_rounded,

                        color: Colors.white70,

                        size: 28,

                      ),

                    ),

                  ),



                // Banner ad at bottom

                if (AdManager.hasBannerAd && _engine.state != GameState.playing)

                  Positioned(

                    bottom: 0,

                    left: 0,

                    right: 0,

                    child: SizedBox(

                      height: AdManager.bannerAd!.size.height.toDouble(),

                      child: AdWidget(ad: AdManager.bannerAd!),

                    ),

                  ),

              ],

            ),

          );

        },

      ),

    );

  }



  Widget _buildReadyOverlay() {

    return Center(

      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          const SizedBox(height: 100),

          Container(

            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),

            decoration: BoxDecoration(

              color: Colors.black.withOpacity(0.4),

              borderRadius: BorderRadius.circular(20),

            ),

            child: Column(

              children: [

                const Text(

                  'TAP TO PLAY',

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 28,

                    fontWeight: FontWeight.w800,

                    letterSpacing: 3,

                    shadows: [

                      Shadow(

                        offset: Offset(2, 2),

                        blurRadius: 4,

                        color: Colors.black38,

                      ),

                    ],

                  ),

                ),

                const SizedBox(height: 8),

                Text(

                  '${widget.difficulty.emoji} ${widget.difficulty.name} Mode',

                  style: TextStyle(

                    color: widget.difficulty.color,

                    fontSize: 16,

                    fontWeight: FontWeight.w600,

                  ),

                ),

              ],

            ),

          ),

          const SizedBox(height: 30),

          // Animated hand icon

          TweenAnimationBuilder<double>(

            tween: Tween(begin: 0, end: 1),

            duration: const Duration(milliseconds: 800),

            builder: (context, value, child) {

              return Opacity(

                opacity: (value * 2).clamp(0, 1),

                child: Transform.translate(

                  offset: Offset(0, (1 - value) * 20),

                  child: const Text(

                    '👆',

                    style: TextStyle(fontSize: 40),

                  ),

                ),

              );

            },

          ),

        ],

      ),

    );

  }

}



class _GamePainter extends CustomPainter {

  final GameEngine engine;



  _GamePainter({required this.engine});



  @override

  void paint(Canvas canvas, Size size) {

    // Sky gradient

    final skyGradient = LinearGradient(

      begin: Alignment.topCenter,

      end: Alignment.bottomCenter,

      colors: [

        GameColors.skyTopDay,

        GameColors.skyMiddleDay,

        GameColors.skyBottomDay,

      ],

    );

    final skyPaint = Paint()

      ..shader = skyGradient.createShader(

        Rect.fromLTWH(0, 0, size.width, size.height),

      );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);



    // Clouds

    engine.cloudManager.paint(canvas);



    // Pipes

    engine.pipeManager.paint(canvas, size);



    // Particles

    engine.particleManager.paint(canvas);



    // Bird

    engine.bird.paint(canvas, size);



    // Ground

    engine.ground.paint(canvas, size);

  }



  @override

  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;

}