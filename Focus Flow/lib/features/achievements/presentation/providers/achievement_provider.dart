import 'package:flutter/material.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/models/achievement_model.dart';

class AchievementProvider with ChangeNotifier {
  final StorageService _storageService;

  List<Achievement> _achievements = [];

  AchievementProvider(this._storageService) {
    _initAchievements();
    checkAchievements();
  }

  List<Achievement> get achievements => _achievements;

  void _initAchievements() {
    _achievements = [
      Achievement(
        id: 'beginner',
        title: 'Beginner',
        description: 'Complete 5 focus sessions.',
        iconName: 'egg',
        targetValue: 5,
        unit: 'sessions',
      ),
      Achievement(
        id: 'focus_master',
        title: 'Focus Master',
        description: 'Complete 50 focus sessions.',
        iconName: 'target',
        targetValue: 50,
        unit: 'sessions',
      ),
      Achievement(
        id: 'study_warrior',
        title: 'Study Warrior',
        description: 'Study for a total of 10 hours.',
        iconName: 'shield',
        targetValue: 10,
        unit: 'hours',
      ),
      Achievement(
        id: 'consistency_king',
        title: 'Consistency King',
        description: 'Maintain a 7-day study streak.',
        iconName: 'crown',
        targetValue: 7,
        unit: 'days',
      ),
      Achievement(
        id: 'productivity_legend',
        title: 'Productivity Legend',
        description: 'Complete 100 focus sessions.',
        iconName: 'trophy',
        targetValue: 100,
        unit: 'sessions',
      ),
    ];
  }

  void checkAchievements() {
    final List<Map<String, dynamic>> history = _storageService.getSessionHistory();
    final int streak = _storageService.streakCount;
    final List<String> unlockedIds = _storageService.unlockedAchievements;

    // Calculate metrics
    int totalFocusSessions = 0;
    int totalFocusMinutes = 0;

    for (var session in history) {
      final String type = session['type'] ?? 'focus';
      final int duration = session['durationMinutes'] ?? 0;
      if (type == 'focus') {
        totalFocusSessions++;
        totalFocusMinutes += duration;
      }
    }

    final double totalHours = totalFocusMinutes / 60.0;

    bool newlyUnlocked = false;

    for (var achievement in _achievements) {
      // Load current unlocked status
      bool previouslyUnlocked = unlockedIds.contains(achievement.id);
      
      num value = 0;
      if (achievement.id == 'beginner' ||
          achievement.id == 'focus_master' ||
          achievement.id == 'productivity_legend') {
        value = totalFocusSessions;
      } else if (achievement.id == 'study_warrior') {
        value = totalHours;
      } else if (achievement.id == 'consistency_king') {
        value = streak;
      }

      achievement.currentValue = value;
      achievement.progress = (value / achievement.targetValue).clamp(0.0, 1.0);
      
      if (value >= achievement.targetValue) {
        achievement.isUnlocked = true;
        if (!previouslyUnlocked) {
          _storageService.unlockAchievement(achievement.id);
          newlyUnlocked = true;
        }
      } else {
        achievement.isUnlocked = previouslyUnlocked; // Fallback in case of storage consistency
      }
    }

    if (newlyUnlocked) {
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  void resetAchievements() {
    // Achievements are reset when stats are cleared
    _initAchievements();
    checkAchievements();
  }
}
