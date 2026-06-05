import 'package:shared_preferences/shared_preferences.dart';



class StorageManager {

  static late SharedPreferences _prefs;



  static Future<void> init() async {

    _prefs = await SharedPreferences.getInstance();

  }



  static int getHighScore(String difficulty) {

    return _prefs.getInt('high_score_$difficulty') ?? 0;

  }



  static Future<void> setHighScore(String difficulty, int score) async {

    int current = getHighScore(difficulty);

    if (score > current) {

      await _prefs.setInt('high_score_$difficulty', score);

    }

  }



  static int getTotalGames() {

    return _prefs.getInt('total_games') ?? 0;

  }



  static Future<void> incrementTotalGames() async {

    int current = getTotalGames();

    await _prefs.setInt('total_games', current + 1);

  }



  static bool isSoundEnabled() {

    return _prefs.getBool('sound_enabled') ?? true;

  }



  static Future<void> setSoundEnabled(bool enabled) async {

    await _prefs.setBool('sound_enabled', enabled);

  }



  static bool isVibrationEnabled() {

    return _prefs.getBool('vibration_enabled') ?? true;

  }



  static Future<void> setVibrationEnabled(bool enabled) async {

    await _prefs.setBool('vibration_enabled', enabled);

  }



  static String getSelectedDifficulty() {

    return _prefs.getString('selected_difficulty') ?? 'easy';

  }



  static Future<void> setSelectedDifficulty(String difficulty) async {

    await _prefs.setString('selected_difficulty', difficulty);

  }



  static int getSelectedBirdSkin() {

    return _prefs.getInt('bird_skin') ?? 0;

  }



  static Future<void> setSelectedBirdSkin(int skin) async {

    await _prefs.setInt('bird_skin', skin);

  }

}