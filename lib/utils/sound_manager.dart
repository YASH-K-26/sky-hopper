import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'storage_manager.dart';

class SoundManager {
  static bool _soundEnabled = true;
  static bool _vibrationEnabled = true;
  static bool _hasVibrator = false;

  // Separate players for each sound (allows simultaneous playback)
  static final AudioPlayer _flapPlayer = AudioPlayer();
  static final AudioPlayer _scorePlayer = AudioPlayer();
  static final AudioPlayer _hitPlayer = AudioPlayer();

  static Future<void> init() async {
    _soundEnabled = StorageManager.isSoundEnabled();
    _vibrationEnabled = StorageManager.isVibrationEnabled();

    // Check if device has vibrator
    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (e) {
      _hasVibrator = false;
    }

    // Pre-configure players for low latency
    await _flapPlayer.setReleaseMode(ReleaseMode.stop);
    await _scorePlayer.setReleaseMode(ReleaseMode.stop);
    await _hitPlayer.setReleaseMode(ReleaseMode.stop);

    await _flapPlayer.setPlayerMode(PlayerMode.lowLatency);
    await _scorePlayer.setPlayerMode(PlayerMode.lowLatency);
    await _hitPlayer.setPlayerMode(PlayerMode.lowLatency);

    // Pre-load sounds
    try {
      await _flapPlayer.setSource(AssetSource('sounds/flap.mp3'));
      await _scorePlayer.setSource(AssetSource('sounds/score.mp3'));
      await _hitPlayer.setSource(AssetSource('sounds/hit.mp3'));
    } catch (e) {
      // Sound files not found, continue without sound
    }
  }

  static bool get soundEnabled => _soundEnabled;
  static bool get vibrationEnabled => _vibrationEnabled;

  static Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    await StorageManager.setSoundEnabled(_soundEnabled);
  }

  static Future<void> toggleVibration() async {
    _vibrationEnabled = !_vibrationEnabled;
    await StorageManager.setVibrationEnabled(_vibrationEnabled);
  }

  static void playFlap() {
    if (_soundEnabled) {
      _flapPlayer.stop();
      _flapPlayer.resume();
    }
    if (_vibrationEnabled && _hasVibrator) {
      Vibration.vibrate(duration: 20, amplitude: 60);
    }
  }

  static void playScore() {
    if (_soundEnabled) {
      _scorePlayer.stop();
      _scorePlayer.resume();
    }
    if (_vibrationEnabled && _hasVibrator) {
      Vibration.vibrate(duration: 40, amplitude: 100);
    }
  }

  static void playHit() {
    if (_soundEnabled) {
      _hitPlayer.stop();
      _hitPlayer.resume();
    }
    if (_vibrationEnabled && _hasVibrator) {
      Vibration.vibrate(
        pattern: [0, 100, 50, 200],
        intensities: [0, 200, 0, 255],
      );
    }
  }

  static void playButton() {
    if (_vibrationEnabled && _hasVibrator) {
      Vibration.vibrate(duration: 15, amplitude: 50);
    }
  }

  static void dispose() {
    _flapPlayer.dispose();
    _scorePlayer.dispose();
    _hitPlayer.dispose();
  }
}