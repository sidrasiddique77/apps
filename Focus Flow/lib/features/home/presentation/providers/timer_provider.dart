import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/audio_service.dart';

enum TimerState { idle, running, paused }
enum TimerMode { focus, shortBreak, longBreak }

class TimerProvider with ChangeNotifier {
  final StorageService _storageService;
  final NotificationService _notificationService;
  final AudioService _audioService;

  TimerProvider(this._storageService, this._notificationService, this._audioService) {
    _loadSettings();
  }

  // Timer State Properties
  TimerState _state = TimerState.idle;
  TimerMode _mode = TimerMode.focus;
  int _cycleStep = 1; // 1 to 8: Odd = Focus, Even (2,4,6) = Short Break, 8 = Long Break
  int _secondsRemaining = 25 * 60;
  int _durationSeconds = 25 * 60;
  
  Timer? _ticker;
  
  // Ambient Sound configuration
  String _currentAmbientTrack = 'none'; // 'none', 'ambient_rain', 'ambient_waves', 'ambient_hum'

  // Callbacks to notify stats and achievements when a session completes
  VoidCallback? onSessionCompletedCallback;

  // Getters
  TimerState get state => _state;
  TimerMode get mode => _mode;
  int get cycleStep => _cycleStep;
  int get secondsRemaining => _secondsRemaining;
  int get durationSeconds => _durationSeconds;
  String get currentAmbientTrack => _currentAmbientTrack;

  bool get isRunning => _state == TimerState.running;
  bool get isPaused => _state == TimerState.paused;
  bool get isIdle => _state == TimerState.idle;

  double get progressPercentage {
    if (_durationSeconds == 0) return 0.0;
    return (_durationSeconds - _secondsRemaining) / _durationSeconds;
  }

  String get timeString {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get modeString {
    switch (_mode) {
      case TimerMode.focus:
        return 'Focus Session';
      case TimerMode.shortBreak:
        return 'Short Break';
      case TimerMode.longBreak:
        return 'Long Break';
    }
  }

  void _loadSettings() {
    _updateDuration();
    _secondsRemaining = _durationSeconds;
  }

  void _updateDuration() {
    switch (_mode) {
      case TimerMode.focus:
        _durationSeconds = _storageService.focusDuration * 60;
        break;
      case TimerMode.shortBreak:
        _durationSeconds = _storageService.shortBreakDuration * 60;
        break;
      case TimerMode.longBreak:
        _durationSeconds = _storageService.longBreakDuration * 60;
        break;
    }
  }

  // Refresh settings when changed in SettingsScreen
  void refreshSettings() {
    if (_state == TimerState.idle) {
      _loadSettings();
      notifyListeners();
    }
  }

  // Ambient track switcher
  void setAmbientTrack(String track) {
    _currentAmbientTrack = track;
    if (_state == TimerState.running && track != 'none') {
      _audioService.playAmbient(track);
    } else {
      _audioService.stopAmbient();
    }
    notifyListeners();
  }

  // Timer actions
  void startTimer() {
    if (_state == TimerState.running) return;

    _state = TimerState.running;
    _audioService.updateSoundSetting(_storageService.soundEnabled);
    
    if (_currentAmbientTrack != 'none') {
      _audioService.playAmbient(_currentAmbientTrack);
    }

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });

    // Notify sound and vibration started
    _triggerHapticFeedback();
    
    // Notification for session start
    _notificationService.showNotification(
      id: 1,
      title: 'Session Started',
      body: 'Your $modeString is now active. Keep going!',
    );

    notifyListeners();
  }

  void pauseTimer() {
    if (_state != TimerState.running) return;

    _state = TimerState.paused;
    _ticker?.cancel();
    _audioService.stopAmbient();
    _triggerHapticFeedback();
    
    notifyListeners();
  }

  void resumeTimer() {
    startTimer();
  }

  void resetTimer() {
    _state = TimerState.idle;
    _ticker?.cancel();
    _audioService.stopAmbient();
    _audioService.stopAlarm();
    _loadSettings();
    _triggerHapticFeedback();
    
    notifyListeners();
  }

  void skipSession() {
    _ticker?.cancel();
    _audioService.stopAmbient();
    _audioService.stopAlarm();
    _triggerHapticFeedback();
    
    _advanceCycle(userSkipped: true);
    notifyListeners();
  }

  void _tick() {
    if (_secondsRemaining > 0) {
      _secondsRemaining--;
      notifyListeners();
    } else {
      _sessionCompleted();
    }
  }

  void _sessionCompleted() {
    _ticker?.cancel();
    _state = TimerState.idle;
    _audioService.stopAmbient();
    
    // Sound & Haptics alert
    _audioService.playAlarm();
    _triggerCompletionHaptics();

    // Trigger local notification
    _notificationService.showNotification(
      id: 2,
      title: 'Session Finished!',
      body: 'Congratulations! Your $modeString is complete.',
    );

    // Save session in stats if it was a Focus session
    if (_mode == TimerMode.focus) {
      final session = {
        'date': DateTime.now().toIso8601String().split('T')[0],
        'durationMinutes': _storageService.focusDuration,
        'type': 'focus',
      };
      _storageService.saveSession(session);
      _storageService.checkAndUpdateStreak();
      
      // Notify callbacks (stats/achievements reload)
      if (onSessionCompletedCallback != null) {
        onSessionCompletedCallback!();
      }
    }

    // Advance to next session and auto-start it
    _advanceCycle(userSkipped: false);
    
    // Auto start the next session
    startTimer();
  }

  void _advanceCycle({required bool userSkipped}) {
    // Current cycle step transitions: 1 to 8
    _cycleStep++;
    if (_cycleStep > 8) {
      _cycleStep = 1;
    }

    // Update timer mode based on cycle step
    if (_cycleStep % 2 != 0) {
      _mode = TimerMode.focus;
    } else if (_cycleStep == 8) {
      _mode = TimerMode.longBreak;
    } else {
      _mode = TimerMode.shortBreak;
    }

    _loadSettings();
  }

  void _triggerHapticFeedback() {
    if (_storageService.vibrationEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  void _triggerCompletionHaptics() {
    if (_storageService.vibrationEnabled) {
      HapticFeedback.vibrate();
      Future.delayed(const Duration(milliseconds: 300), () {
        HapticFeedback.vibrate();
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _audioService.dispose();
    super.dispose();
  }
}
