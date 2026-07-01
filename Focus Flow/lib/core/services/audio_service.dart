import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _ambientPlayer = AudioPlayer();
  final AudioPlayer _alarmPlayer = AudioPlayer();
  
  bool _isSoundEnabled = true;

  void updateSoundSetting(bool enabled) {
    _isSoundEnabled = enabled;
    if (!enabled) {
      stopAmbient();
      stopAlarm();
    }
  }

  Future<void> playAmbient(String trackName) async {
    if (!_isSoundEnabled) return;
    try {
      await _ambientPlayer.stop();
      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      // AssetSource is relative to the assets/ folder
      await _ambientPlayer.play(AssetSource('audio/$trackName.wav'));
    } catch (e) {
      print('Error playing ambient audio: $e');
    }
  }

  Future<void> stopAmbient() async {
    try {
      await _ambientPlayer.stop();
    } catch (e) {
      print('Error stopping ambient audio: $e');
    }
  }

  Future<void> playAlarm() async {
    if (!_isSoundEnabled) return;
    try {
      await _alarmPlayer.stop();
      await _alarmPlayer.setReleaseMode(ReleaseMode.release);
      await _alarmPlayer.play(AssetSource('audio/alarm.wav'));
    } catch (e) {
      print('Error playing alarm audio: $e');
    }
  }

  Future<void> stopAlarm() async {
    try {
      await _alarmPlayer.stop();
    } catch (e) {
      print('Error stopping alarm audio: $e');
    }
  }

  void dispose() {
    _ambientPlayer.dispose();
    _alarmPlayer.dispose();
  }
}
