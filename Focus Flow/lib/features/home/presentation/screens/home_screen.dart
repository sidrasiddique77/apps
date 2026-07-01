import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:focusflow/features/home/presentation/providers/timer_provider.dart';
import 'package:focusflow/features/statistics/presentation/providers/stats_provider.dart';
import 'package:focusflow/features/achievements/presentation/providers/achievement_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statsProvider = Provider.of<StatsProvider>(context);
    final achievementProvider = Provider.of<AchievementProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow'),
        actions: [
          // Sound indicator status
          IconButton(
            icon: const Icon(Icons.music_note),
            tooltip: 'Ambient Sounds',
            onPressed: () => _showAmbientSelector(context),
          ),
        ],
      ),
      body: Consumer<TimerProvider>(
        builder: (context, timer, child) {
          // Sync stats provider on timer completion callback
          timer.onSessionCompletedCallback = () {
            statsProvider.loadStats();
            achievementProvider.checkAchievements();
          };

          Color progressColor;
          Color glowColor;
          switch (timer.mode) {
            case TimerMode.focus:
              progressColor = theme.colorScheme.primary;
              glowColor = theme.colorScheme.primary.withOpacity(0.3);
              break;
            case TimerMode.shortBreak:
              progressColor = const Color(0xFF10B981); // Emerald
              glowColor = const Color(0xFF10B981).withOpacity(0.3);
              break;
            case TimerMode.longBreak:
              progressColor = const Color(0xFF3B82F6); // Blue
              glowColor = const Color(0xFF3B82F6).withOpacity(0.3);
              break;
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  // Timer Circular indicator
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: glowColor,
                            blurRadius: 40,
                            spreadRadius: 5,
                          )
                        ],
                      ),
                      child: CircularPercentIndicator(
                        radius: 140.0,
                        lineWidth: 16.0,
                        percent: timer.progressPercentage,
                        circularStrokeCap: CircularStrokeCap.round,
                        backgroundColor: theme.brightness == Brightness.dark
                            ? const Color(0xFF201B3D)
                            : const Color(0xFFE2E8F0),
                        progressColor: progressColor,
                        animation: true,
                        animateFromLastPercent: true,
                        animationDuration: 300,
                        center: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              timer.timeString,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                fontFeatures: [const FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: progressColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: progressColor.withOpacity(0.3), width: 1),
                              ),
                              child: Text(
                                timer.modeString.toUpperCase(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: progressColor,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Timer Action Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Reset Button
                      _buildTimerButton(
                        icon: Icons.replay,
                        onPressed: timer.resetTimer,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7) ?? Colors.grey,
                        context: context,
                        tooltip: 'Reset Timer',
                      ),
                      const SizedBox(width: 24),
                      // Play / Pause Button
                      GestureDetector(
                        onTap: timer.isRunning ? timer.pauseTimer : timer.startTimer,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: progressColor,
                            boxShadow: [
                              BoxShadow(
                                color: progressColor.withOpacity(0.4),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: Icon(
                            timer.isRunning ? Icons.pause : Icons.play_arrow,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Skip Button
                      _buildTimerButton(
                        icon: Icons.skip_next,
                        onPressed: timer.skipSession,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7) ?? Colors.grey,
                        context: context,
                        tooltip: 'Skip Session',
                      ),
                    ],
                  ),
                  const SizedBox(height: 35),
                  
                  // Ambient Selector Chip List Bar
                  _buildAmbientSelectorBar(context, timer),
                  
                  const SizedBox(height: 35),
                  
                  // Today's Stats Overview Card
                  _buildSessionInfoCard(context, statsProvider),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimerButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    required BuildContext context,
    required String tooltip,
  }) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF201B3D)
                : const Color(0xFFEDF2F7),
          ),
          child: Icon(
            icon,
            size: 26,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildAmbientSelectorBar(BuildContext context, TimerProvider timer) {
    final theme = Theme.of(context);
    final tracks = [
      {'id': 'none', 'label': 'Silence', 'icon': Icons.volume_off},
      {'id': 'ambient_rain', 'label': 'Rain', 'icon': Icons.grain},
      {'id': 'ambient_waves', 'label': 'Waves', 'icon': Icons.waves},
      {'id': 'ambient_hum', 'label': 'Drone', 'icon': Icons.blur_on},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
          child: Text(
            'Focus Soundtracks',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: tracks.map((track) {
            final isSelected = timer.currentAmbientTrack == track['id'];
            final color = isSelected ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color?.withOpacity(0.5);
            return GestureDetector(
              onTap: () => timer.setAmbientTrack(track['id'] as String),
              child: Container(
                width: 70,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary.withOpacity(0.15)
                      : theme.brightness == Brightness.dark
                          ? const Color(0xFF17132B)
                          : const Color(0xFFEDF2F7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(track['icon'] as IconData, color: color, size: 22),
                    const SizedBox(height: 6),
                    Text(
                      track['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSessionInfoCard(BuildContext context, StatsProvider stats) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: theme.brightness == Brightness.dark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: theme.colorScheme.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  "Today's Progress",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '${stats.todaySessionsCount}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Completed Sessions',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.black12,
                ),
                Column(
                  children: [
                    Text(
                      stats.todayFocusTimeFormatted,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Focus Time',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAmbientSelector(BuildContext context) {
    // Already implemented as direct slider-chips on screen, but can keep as redundant action helper or simply show an info dialog
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ambient Soundtracks'),
          content: const Text(
            'Use ambient sounds to block distractions. Choose a track directly from the Home Screen panel under the timer controls!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            )
          ],
        );
      },
    );
  }
}
