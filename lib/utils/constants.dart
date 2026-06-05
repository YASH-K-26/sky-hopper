class GameConstants {

  // Bird

  static const double birdSize = 35.0;

  static const double birdX = 80.0;

  static const double flapStrength = -8.5;

  static const double maxVelocity = 12.0;



  // Physics

  static const double gravityEasy = 0.35;

  static const double gravityMedium = 0.45;

  static const double gravityHard = 0.55;



  // Pipes

  static const double pipeWidth = 65.0;

  static const double pipeGapEasy = 200.0;

  static const double pipeGapMedium = 165.0;

  static const double pipeGapHard = 135.0;



  static const double pipeSpeedEasy = 2.5;

  static const double pipeSpeedMedium = 3.5;

  static const double pipeSpeedHard = 5.0;



  static const double pipeSpawnDistanceEasy = 320.0;

  static const double pipeSpawnDistanceMedium = 280.0;

  static const double pipeSpawnDistanceHard = 240.0;



  // Speed increase per score

  static const double speedIncrementEasy = 0.02;

  static const double speedIncrementMedium = 0.04;

  static const double speedIncrementHard = 0.06;



  // Ground

  static const double groundHeight = 80.0;



  // Game

  static const double frameRate = 60.0;

  static const int frameDuration = 16; // ~60fps



  // Particle

  static const int maxParticles = 30;



  // AdMob Test IDs (replace with real ones before publishing)

  static const String bannerAdUnitId = 'ca-app-pub-1544045844677723/3044249700';

  static const String interstitialAdUnitId = 'ca-app-pub-1544045844677723/8252648277';

  static const String rewardedAdUnitId = 'ca-app-pub-1544045844677723/8595959286';

}