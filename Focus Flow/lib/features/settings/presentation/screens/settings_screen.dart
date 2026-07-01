import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focusflow/core/services/storage_service.dart';
import 'package:focusflow/core/theme/theme_provider.dart';
import 'package:focusflow/features/home/presentation/providers/timer_provider.dart';
import 'package:focusflow/features/statistics/presentation/providers/stats_provider.dart';
import 'package:focusflow/features/achievements/presentation/providers/achievement_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Services & Providers
    final storage = Provider.of<StorageService>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    final statsProvider = Provider.of<StatsProvider>(context, listen: false);
    final achievementProvider = Provider.of<AchievementProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Session Durations Category
              _buildSectionHeader(context, 'Timer Durations'),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                color: isDark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    children: [
                      _buildDurationSlider(
                        context,
                        title: 'Focus Duration',
                        value: storage.focusDuration.toDouble(),
                        min: 5.0,
                        max: 60.0,
                        divisions: 11, // steps of 5 mins (5,10,15...60)
                        unit: 'mins',
                        onChanged: (val) {
                          storage.focusDuration = val.toInt();
                          timerProvider.refreshSettings();
                        },
                      ),
                      const Divider(height: 24, color: Colors.white10),
                      _buildDurationSlider(
                        context,
                        title: 'Short Break',
                        value: storage.shortBreakDuration.toDouble(),
                        min: 1.0,
                        max: 20.0,
                        divisions: 19, // steps of 1 min
                        unit: 'mins',
                        onChanged: (val) {
                          storage.shortBreakDuration = val.toInt();
                          timerProvider.refreshSettings();
                        },
                      ),
                      const Divider(height: 24, color: Colors.white10),
                      _buildDurationSlider(
                        context,
                        title: 'Long Break',
                        value: storage.longBreakDuration.toDouble(),
                        min: 5.0,
                        max: 45.0,
                        divisions: 8, // steps of 5 mins
                        unit: 'mins',
                        onChanged: (val) {
                          storage.longBreakDuration = val.toInt();
                          timerProvider.refreshSettings();
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. Preferences Category
              _buildSectionHeader(context, 'Preferences'),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                color: isDark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(Icons.volume_up, color: theme.colorScheme.primary),
                        title: const Text('Sound Alerts'),
                        subtitle: const Text('Play sound on timer completion'),
                        value: storage.soundEnabled,
                        onChanged: (val) {
                          storage.soundEnabled = val;
                          timerProvider.refreshSettings();
                          // Force redraw in Settings
                          (context as Element).markNeedsBuild();
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white10),
                      SwitchListTile(
                        secondary: Icon(Icons.vibration, color: theme.colorScheme.primary),
                        title: const Text('Vibrate Feedback'),
                        subtitle: const Text('Vibrate on keypress & complete'),
                        value: storage.vibrationEnabled,
                        onChanged: (val) {
                          storage.vibrationEnabled = val;
                          timerProvider.refreshSettings();
                          (context as Element).markNeedsBuild();
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white10),
                      SwitchListTile(
                        secondary: Icon(Icons.dark_mode, color: theme.colorScheme.primary),
                        title: const Text('Dark Mode'),
                        subtitle: const Text('Enable midnight styling theme'),
                        value: themeProvider.isDarkMode,
                        onChanged: (val) {
                          themeProvider.toggleTheme();
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 3. Danger Zone
              _buildSectionHeader(context, 'Danger Zone'),
              const SizedBox(height: 10),
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.delete_forever),
                    label: const Text(
                      'RESET STATISTICS & DATA',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                    onPressed: () => _confirmReset(
                      context,
                      statsProvider,
                      achievementProvider,
                      timerProvider,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDurationSlider(
    BuildContext context, {
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required ValueChanged<double> onChanged,
  }) {
    final theme = Theme.of(context);

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${value.toInt()} $unit',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: (newVal) {
                setState(() {
                  value = newVal;
                });
                onChanged(newVal);
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmReset(
    BuildContext context,
    StatsProvider stats,
    AchievementProvider achievements,
    TimerProvider timer,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset Application Data?'),
          content: const Text(
            'This action is permanent and will completely erase your completed sessions logs, streaks, and unlocked achievement badges. The timer will also be reset.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
              onPressed: () {
                Navigator.pop(context);
                stats.resetStats();
                achievements.resetAchievements();
                timer.resetTimer();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All focus statistics and achievements have been reset.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Reset Everything'),
            ),
          ],
        );
      },
    );
  }
}
