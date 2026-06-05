import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/constants.dart';

//import '../utils/colors.dart';

import '../utils/sound_manager.dart';

import '../utils/storage_manager.dart';

import 'bird.dart';

import 'pipe.dart';

import 'ground.dart';

import 'cloud.dart';

import 'particle.dart';

import 'difficulty.dart';



enum GameState { ready, playing, gameOver }



class GameEngine extends ChangeNotifier {

  late Bird bird;

  late PipeManager pipeManager;

  late Ground ground;

  late CloudManager cloudManager;

  late ParticleManager particleManager;

  late DifficultyConfig difficulty;



  GameState state = GameState.ready;

  int score = 0;

  int highScore = 0;

  bool isNewHighScore = false;



  double _currentSpeed = 0;

  Timer? _gameTimer;

  Size _screenSize = Size.zero;



  double _readyBirdBob = 0;

  double _readyBirdBobDir = 1;



  // Score flash

  double scoreFlash = 0;



  GameEngine() {

    difficulty = DifficultyConfig.fromString(StorageManager.getSelectedDifficulty());

    bird = Bird(x: GameConstants.birdX, y: 300);

    pipeManager = PipeManager();

    ground = Ground();

    cloudManager = CloudManager();

    particleManager = ParticleManager();

    SoundManager.init();

  }



  void setScreenSize(Size size) {

    if (_screenSize == Size.zero) {

      _screenSize = size;

      bird.y = size.height * 0.4;

      cloudManager.init(size.width, size.height);

    }

    _screenSize = size;

  }



  void setDifficulty(DifficultyConfig config) {

    difficulty = config;

    StorageManager.setSelectedDifficulty(config.name.toLowerCase());

    highScore = StorageManager.getHighScore(config.name.toLowerCase());

    notifyListeners();

  }



  void setBirdSkin(int index) {

    bird.skinIndex = index;

    StorageManager.setSelectedBirdSkin(index);

    notifyListeners();

  }



  void startGame() {

    if (state == GameState.playing) return;



    state = GameState.playing;

    score = 0;

    isNewHighScore = false;

    _currentSpeed = difficulty.pipeSpeed;

    highScore = StorageManager.getHighScore(difficulty.name.toLowerCase());



    bird.reset(_screenSize.height * 0.4);

    pipeManager.reset(_screenSize.width);

    ground.reset();

    particleManager.clear();



    bird.flap();

    SoundManager.playFlap();



    _startGameLoop();

    notifyListeners();

  }



  void _startGameLoop() {

    _gameTimer?.cancel();

    _gameTimer = Timer.periodic(

      const Duration(milliseconds: GameConstants.frameDuration),

      (_) => _update(),

    );

  }



  void tap() {

    switch (state) {

      case GameState.ready:

        startGame();

        break;

      case GameState.playing:

        bird.flap();

        SoundManager.playFlap();

        break;

      case GameState.gameOver:

        break;

    }

  }



  void _update() {

    if (state == GameState.ready) {

      _readyBirdBob += 0.05 * _readyBirdBobDir;

      if (_readyBirdBob.abs() > 1) _readyBirdBobDir *= -1;

      bird.y = _screenSize.height * 0.4 + _readyBirdBob * 8;

      cloudManager.update(_screenSize.width, _screenSize.height);

      notifyListeners();

      return;

    }



    if (state != GameState.playing && state != GameState.gameOver) return;



    // Update bird

    bird.update(difficulty.gravity);



    if (state == GameState.playing) {

      // Update pipes

      pipeManager.update(_currentSpeed);

      pipeManager.spawnPipe(

        _screenSize.width,

        _screenSize.height,

        difficulty.pipeGap,

        difficulty.pipeSpawnDistance,

        score,

      );



      // Update ground

      ground.update(_currentSpeed);



      // Update clouds

      cloudManager.update(_screenSize.width, _screenSize.height);



      // Check scoring

      int newPoints = pipeManager.checkScore(bird.x);

      if (newPoints > 0) {

        score += newPoints;

        scoreFlash = 1.0;

        _currentSpeed = difficulty.pipeSpeed + (score * difficulty.speedIncrement);



        SoundManager.playScore();



        // Emit particles at bird position

        particleManager.emitScoreParticles(bird.x, bird.y);

      }



      // Score flash decay

      if (scoreFlash > 0) {

        scoreFlash -= 0.05;

        if (scoreFlash < 0) scoreFlash = 0;

      }



      // Check collision with pipes

      if (pipeManager.checkCollision(bird.hitBox)) {

        _handleDeath();

      }



      // Check ground collision

      if (bird.y + GameConstants.birdSize / 2 >=

          _screenSize.height - GameConstants.groundHeight) {

        bird.y = _screenSize.height - GameConstants.groundHeight - GameConstants.birdSize / 2;

        if (bird.isAlive) {

          _handleDeath();

        }

      }



      // Check ceiling

      if (bird.y - GameConstants.birdSize / 2 <= 0) {

        bird.y = GameConstants.birdSize / 2;

        bird.velocity = 0;

      }

    }



    if (state == GameState.gameOver) {

      // Bird falls after death

      if (bird.y + GameConstants.birdSize / 2 <

          _screenSize.height - GameConstants.groundHeight) {

        // Still falling

      } else {

        bird.y = _screenSize.height - GameConstants.groundHeight - GameConstants.birdSize / 2;

        bird.velocity = 0;

      }

    }



    // Update particles

    particleManager.update();



    notifyListeners();

  }



  void _handleDeath() {

    bird.die();

    state = GameState.gameOver;

    SoundManager.playHit();



    particleManager.emitDeathParticles(bird.x, bird.y);



    // Save score

    int previousHigh = StorageManager.getHighScore(difficulty.name.toLowerCase());

    if (score > previousHigh) {

      isNewHighScore = true;

      StorageManager.setHighScore(difficulty.name.toLowerCase(), score);

      highScore = score;

    }

    StorageManager.incrementTotalGames();



    _gameTimer?.cancel();



    // Delayed notification for game over screen

    Future.delayed(const Duration(milliseconds: 800), () {

      notifyListeners();

    });

  }



  void resetToReady() {

    state = GameState.ready;

    score = 0;

    isNewHighScore = false;

    bird.reset(_screenSize.height * 0.4);

    pipeManager.reset(_screenSize.width);

    ground.reset();

    particleManager.clear();



    _gameTimer?.cancel();

    _startGameLoop();

    notifyListeners();

  }



  @override

  void dispose() {

    _gameTimer?.cancel();

    super.dispose();

  }

}