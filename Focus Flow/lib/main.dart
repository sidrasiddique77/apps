import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/storage_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/audio_service.dart';
import 'core/theme/theme_provider.dart';
import 'core/constants/app_themes.dart';

import 'features/home/presentation/providers/timer_provider.dart';
import 'features/statistics/presentation/providers/stats_provider.dart';
import 'features/achievements/presentation/providers/achievement_provider.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Resilient SharedPreferences initialization
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('FocusFlow SharedPreferences init crash: $e');
  }
  
  final storageService = StorageService(prefs);

  // Resilient Notification initialization
  final notificationService = NotificationService();
  try {
    await notificationService.init();
    await notificationService.requestPermissions();
  } catch (e) {
    debugPrint('FocusFlow Notification init crash: $e');
  }

  // Resilient Audio initialization
  final audioService = AudioService();
  try {
    audioService.updateSoundSetting(storageService.soundEnabled);
  } catch (e) {
    debugPrint('FocusFlow Audio init crash: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<AudioService>.value(value: audioService),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(storageService),
        ),
        ChangeNotifierProvider<TimerProvider>(
          create: (_) => TimerProvider(storageService, notificationService, audioService),
        ),
        ChangeNotifierProvider<StatsProvider>(
          create: (_) => StatsProvider(storageService),
        ),
        ChangeNotifierProvider<AchievementProvider>(
          create: (_) => AchievementProvider(storageService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      home: const SplashScreen(),
    );
  }
}
