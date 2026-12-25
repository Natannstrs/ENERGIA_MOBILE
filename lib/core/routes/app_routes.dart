import 'package:flutter/material.dart';
import '../../models/mission.dart';
import '../../screens/splash_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/level_screen.dart';
import '../../screens/encyclopedia_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/game_screen.dart';
import '../../screens/tutorial_screen.dart';

/// Sistem rute bernama (Named Routes) aplikasi ENERGIA
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String levels = '/levels';
  static const String encyclopedia = '/encyclopedia';
  static const String settings = '/settings';
  static const String game = '/game';
  static const String tutorial = '/tutorial';
  static const String interactiveTutorial = '/interactive-tutorial';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashScreen(),
        onboarding: (context) => const OnboardingScreen(),
        home: (context) => const HomeScreen(),
        levels: (context) => const LevelScreen(),
        encyclopedia: (context) => const EncyclopediaScreen(),
        settings: (context) => const SettingsScreen(),
        tutorial: (context) => const TutorialScreen(),
        interactiveTutorial: (context) => const GameScreen(isTutorialMode: true),
        game: (context) {
          final mission = ModalRoute.of(context)?.settings.arguments as Mission?;
          return GameScreen(initialMission: mission);
        },
      };
}
