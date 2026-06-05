import '../utils/constants.dart';

import '../utils/colors.dart';

import 'package:flutter/material.dart';



enum DifficultyLevel { easy, medium, hard }



class DifficultyConfig {

  final DifficultyLevel level;

  final String name;

  final double gravity;

  final double pipeGap;

  final double pipeSpeed;

  final double pipeSpawnDistance;

  final double speedIncrement;

  final Color color;

  final String emoji;

  final String description;



  const DifficultyConfig({

    required this.level,

    required this.name,

    required this.gravity,

    required this.pipeGap,

    required this.pipeSpeed,

    required this.pipeSpawnDistance,

    required this.speedIncrement,

    required this.color,

    required this.emoji,

    required this.description,

  });



  static DifficultyConfig easy = DifficultyConfig(

    level: DifficultyLevel.easy,

    name: 'Easy',

    gravity: GameConstants.gravityEasy,

    pipeGap: GameConstants.pipeGapEasy,

    pipeSpeed: GameConstants.pipeSpeedEasy,

    pipeSpawnDistance: GameConstants.pipeSpawnDistanceEasy,

    speedIncrement: GameConstants.speedIncrementEasy,

    color: GameColors.easyColor,

    emoji: '🌿',

    description: 'Relaxed pace, wide gaps',

  );



  static DifficultyConfig medium = DifficultyConfig(

    level: DifficultyLevel.medium,

    name: 'Medium',

    gravity: GameConstants.gravityMedium,

    pipeGap: GameConstants.pipeGapMedium,

    pipeSpeed: GameConstants.pipeSpeedMedium,

    pipeSpawnDistance: GameConstants.pipeSpawnDistanceMedium,

    speedIncrement: GameConstants.speedIncrementMedium,

    color: GameColors.mediumColor,

    emoji: '🔥',

    description: 'Moderate challenge',

  );



  static DifficultyConfig hard = DifficultyConfig(

    level: DifficultyLevel.hard,

    name: 'Hard',

    gravity: GameConstants.gravityHard,

    pipeGap: GameConstants.pipeGapHard,

    pipeSpeed: GameConstants.pipeSpeedHard,

    pipeSpawnDistance: GameConstants.pipeSpawnDistanceHard,

    speedIncrement: GameConstants.speedIncrementHard,

    color: GameColors.hardColor,

    emoji: '💀',

    description: 'Extreme speed, tight gaps',

  );



  static DifficultyConfig fromString(String name) {

    switch (name.toLowerCase()) {

      case 'medium':

        return medium;

      case 'hard':

        return hard;

      default:

        return easy;

    }

  }



  static List<DifficultyConfig> all = [easy, medium, hard];

}