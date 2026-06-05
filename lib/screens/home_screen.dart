//import 'dart:math';

import 'package:flutter/material.dart';

import '../game/difficulty.dart';

import '../game/bird.dart';

import '../utils/colors.dart';

import '../utils/storage_manager.dart';

import '../utils/sound_manager.dart';

import '../widgets/difficulty_selector.dart';

import '../widgets/animated_button.dart';

import 'game_screen.dart';

import 'settings_screen.dart';



class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});



  @override

  State<HomeScreen> createState() => _HomeScreenState();

}



class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {

  late DifficultyConfig _selectedDifficulty;

  late AnimationController _titleController;

  late AnimationController _floatController;

  late Animation<double> _titleScale;

  late Animation<double> _floatAnimation;

  int _selectedSkin = 0;



  @override

  void initState() {

    super.initState();

    _selectedDifficulty =

        DifficultyConfig.fromString(StorageManager.getSelectedDifficulty());

    _selectedSkin = StorageManager.getSelectedBirdSkin();

    SoundManager.init();



    _titleController = AnimationController(

      duration: const Duration(milliseconds: 1200),

      vsync: this,

    );

    _titleScale = Tween<double>(begin: 0, end: 1).animate(

      CurvedAnimation(parent: _titleController, curve: Curves.elasticOut),

    );

    _titleController.forward();



    _floatController = AnimationController(

      duration: const Duration(milliseconds: 2000),

      vsync: this,

    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(

      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),

    );

  }



  @override

  void dispose() {

    _titleController.dispose();

    _floatController.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            begin: Alignment.topCenter,

            end: Alignment.bottomCenter,

            colors: [

              GameColors.skyTop,

              GameColors.skyMiddle,

              GameColors.skyBottom,

            ],

            stops: [0.0, 0.5, 1.0],

          ),

        ),

        child: SafeArea(

          child: Column(

            children: [

              const SizedBox(height: 10),

              // Settings button

              Align(

                alignment: Alignment.topRight,

                child: Padding(

                  padding: const EdgeInsets.only(right: 16),

                  child: IconButton(

                    onPressed: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) => const SettingsScreen(),

                        ),

                      );

                    },

                    icon: const Icon(Icons.settings, color: Colors.white70, size: 28),

                  ),

                ),

              ),



              const SizedBox(height: 10),



              // Title

              ScaleTransition(

                scale: _titleScale,

                child: Column(

                  children: [

                    const Text(

                      '🐦',

                      style: TextStyle(fontSize: 50),

                    ),

                    ShaderMask(

                      shaderCallback: (bounds) => const LinearGradient(

                        colors: [

                          Color(0xFFFFD54F),

                          Color(0xFFFF7043),

                          Color(0xFFFFD54F),

                        ],

                      ).createShader(bounds),

                      child: const Text(

                        'FLAPPY\nBIRD',

                        textAlign: TextAlign.center,

                        style: TextStyle(

                          fontSize: 48,

                          fontWeight: FontWeight.w900,

                          color: Colors.white,

                          height: 1.1,

                          letterSpacing: 4,

                          shadows: [

                            Shadow(

                              offset: Offset(3, 3),

                              blurRadius: 8,

                              color: Colors.black38,

                            ),

                          ],

                        ),

                      ),

                    ),

                  ],

                ),

              ),



              const SizedBox(height: 20),



              // Bird preview

              AnimatedBuilder(
  animation: _floatAnimation,
  builder: (context, _) {
    return Transform.translate(
      offset: Offset(0, _floatAnimation.value),
      child: _buildBirdPreview(),
    );
  },
),



              const SizedBox(height: 5),



              // Skin selector

              _buildSkinSelector(),



              const Spacer(),



              // Difficulty

              DifficultySelector(

                selected: _selectedDifficulty,

                onChanged: (config) {

                  setState(() => _selectedDifficulty = config);

                },

              ),



              const SizedBox(height: 20),



              // High score

              _buildHighScoreDisplay(),



              const SizedBox(height: 20),



              // Play button

              AnimatedButton(

                text: 'PLAY',

                icon: Icons.play_arrow_rounded,

                color: GameColors.buttonSuccess,

                width: 220,

                height: 60,

                fontSize: 22,

                onPressed: () {

                  Navigator.pushReplacement(

                    context,

                    PageRouteBuilder(

                      pageBuilder: (_, __, ___) => GameScreen(

                        difficulty: _selectedDifficulty,

                        birdSkin: _selectedSkin,

                      ),

                      transitionsBuilder: (_, animation, __, child) {

                        return FadeTransition(opacity: animation, child: child);

                      },

                      transitionDuration: const Duration(milliseconds: 300),

                    ),

                  );

                },

              ),



              const SizedBox(height: 30),

            ],

          ),

        ),

      ),

    );

  }



  Widget _buildBirdPreview() {

    return Container(

      width: 80,

      height: 80,

      decoration: BoxDecoration(

        shape: BoxShape.circle,

        color: Colors.white.withOpacity(0.1),

        border: Border.all(color: Colors.white24),

      ),

      child: CustomPaint(

        painter: _BirdPreviewPainter(skinIndex: _selectedSkin),

      ),

    );

  }



  Widget _buildSkinSelector() {

    return SizedBox(

      height: 50,

      child: Row(

        mainAxisAlignment: MainAxisAlignment.center,

        children: List.generate(Bird.skins.length, (index) {

          bool isSelected = index == _selectedSkin;

          return GestureDetector(

            onTap: () {

              SoundManager.playButton();

              setState(() => _selectedSkin = index);

              StorageManager.setSelectedBirdSkin(index);

            },

            child: AnimatedContainer(

              duration: const Duration(milliseconds: 200),

              margin: const EdgeInsets.symmetric(horizontal: 4),

              width: isSelected ? 40 : 32,

              height: isSelected ? 40 : 32,

              decoration: BoxDecoration(

                shape: BoxShape.circle,

                color: Bird.skins[index][0],

                border: Border.all(

                  color: isSelected ? Colors.white : Colors.white38,

                  width: isSelected ? 3 : 1,

                ),

                boxShadow: isSelected

                    ? [

                        BoxShadow(

                          color: Bird.skins[index][0].withOpacity(0.5),

                          blurRadius: 8,

                        ),

                      ]

                    : [],

              ),

            ),

          );

        }),

      ),

    );

  }



  Widget _buildHighScoreDisplay() {

    int highScore =

        StorageManager.getHighScore(_selectedDifficulty.name.toLowerCase());

    int totalGames = StorageManager.getTotalGames();



    return Container(

      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),

      decoration: BoxDecoration(

        color: Colors.black.withOpacity(0.2),

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: Colors.white12),

      ),

      child: Row(

        mainAxisSize: MainAxisSize.min,

        children: [

          Column(

            children: [

              Text(

                '👑 Best: $highScore',

                style: const TextStyle(

                  color: Color(0xFFFFD54F),

                  fontSize: 16,

                  fontWeight: FontWeight.w700,

                ),

              ),

            ],

          ),

          const SizedBox(width: 30),

          Column(

            children: [

              Text(

                '🎮 Games: $totalGames',

                style: const TextStyle(

                  color: Colors.white70,

                  fontSize: 14,

                  fontWeight: FontWeight.w500,

                ),

              ),

            ],

          ),

        ],

      ),

    );

  }

}



class _BirdPreviewPainter extends CustomPainter {

  final int skinIndex;

  _BirdPreviewPainter({required this.skinIndex});



  @override

  void paint(Canvas canvas, Size size) {

    final bird = Bird(

      x: size.width / 2,

      y: size.height / 2,

      skinIndex: skinIndex,

    );

    bird.paint(canvas, size);

  }



  @override

  bool shouldRepaint(covariant _BirdPreviewPainter oldDelegate) {

    return oldDelegate.skinIndex != skinIndex;

  }

}