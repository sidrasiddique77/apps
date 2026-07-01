import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/achievement_provider.dart';
import 'package:focusflow/features/achievements/data/models/achievement_model.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final achievementProvider = Provider.of<AchievementProvider>(context);

    // Get count of unlocked achievements
    final unlockedCount = achievementProvider.achievements.where((e) => e.isUnlocked).length;
    final totalCount = achievementProvider.achievements.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements & Badges'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Trigger a reload
          achievementProvider.checkAchievements();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Progress Banner Header
                _buildProgressHeader(context, unlockedCount, totalCount),
                const SizedBox(height: 24),

                Text(
                  'Your Badges',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // 2. Badges Grid List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: achievementProvider.achievements.length,
                  itemBuilder: (context, index) {
                    final achievement = achievementProvider.achievements[index];
                    return _buildBadgeCard(context, achievement);
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader(BuildContext context, int unlocked, int total) {
    final theme = Theme.of(context);
    final double percent = total == 0 ? 0.0 : unlocked / total;

    return Card(
      elevation: 0,
      color: theme.colorScheme.primary.withOpacity(0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 8,
                    backgroundColor: theme.brightness == Brightness.dark
                        ? const Color(0xFF201B3D)
                        : Colors.grey.withOpacity(0.2),
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  '${(percent * 100).toInt()}%',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Study Badges',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You have unlocked $unlocked of $total achievements.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeCard(BuildContext context, Achievement achievement) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Choose appropriate icon for badge
    IconData iconData;
    Color badgeColor;
    switch (achievement.iconName) {
      case 'egg':
        iconData = Icons.egg;
        badgeColor = const Color(0xFF10B981); // Emerald
        break;
      case 'target':
        iconData = Icons.gps_fixed;
        badgeColor = const Color(0xFF8B5CF6); // Purple
        break;
      case 'shield':
        iconData = Icons.shield;
        badgeColor = const Color(0xFF3B82F6); // Blue
        break;
      case 'crown':
        iconData = Icons.workspace_premium;
        badgeColor = const Color(0xFFF59E0B); // Amber
        break;
      case 'trophy':
        iconData = Icons.emoji_events;
        badgeColor = const Color(0xFFEF4444); // Red/Rose
        break;
      default:
        iconData = Icons.verified;
        badgeColor = theme.colorScheme.primary;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      color: isDark ? const Color(0xFF17132B) : const Color(0xFFEDF2F7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: achievement.isUnlocked
              ? badgeColor.withOpacity(0.3)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Glowing Badge Circular Ring
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: achievement.isUnlocked
                    ? badgeColor.withOpacity(0.15)
                    : Colors.grey.withOpacity(0.1),
                boxShadow: achievement.isUnlocked
                    ? [
                        BoxShadow(
                          color: badgeColor.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: Icon(
                achievement.isUnlocked ? iconData : Icons.lock,
                size: 30,
                color: achievement.isUnlocked ? badgeColor : Colors.grey,
              ),
            ),
            const SizedBox(width: 18),
            // Middle Content: Title, Description, and Progress
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        achievement.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: achievement.isUnlocked
                              ? (isDark ? Colors.white : Colors.black87)
                              : Colors.grey,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: achievement.isUnlocked
                              ? badgeColor.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          achievement.isUnlocked ? 'UNLOCKED' : 'LOCKED',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: achievement.isUnlocked ? badgeColor : Colors.grey,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    achievement.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: achievement.isUnlocked
                          ? theme.textTheme.bodyMedium?.color
                          : Colors.grey.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Progress slider/bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: achievement.progress,
                          minHeight: 6,
                          backgroundColor: isDark ? const Color(0xFF201B3D) : Colors.grey.withOpacity(0.15),
                          color: achievement.isUnlocked ? badgeColor : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatProgressString(achievement),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${(achievement.progress * 100).toInt()}%',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatProgressString(Achievement achievement) {
    if (achievement.id == 'study_warrior') {
      return '${achievement.currentValue.toStringAsFixed(1)} / ${achievement.targetValue} ${achievement.unit}';
    }
    return '${achievement.currentValue.toInt()} / ${achievement.targetValue} ${achievement.unit}';
  }
}
