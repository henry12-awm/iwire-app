import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:device_preview/device_preview.dart';
import 'package:video_player_win/video_player_win_plugin.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/selection_screen.dart';
import 'screens/movie/movie_screen.dart';
import 'screens/music_screen.dart';
import 'theme/app_theme.dart';

import 'core/app_services.dart';
import 'services/user_profile_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register native Windows video player engine when running on Windows desktop
  if (!kIsWeb && Platform.isWindows) {
    WindowsVideoPlayer.registerWith();
  }
  
  // Initialize user profile and session persistence
  await UserProfileService.instance.init();

  // Wires the API client, session store and repositories used by the auth flow.
  AppServices.configure();

  // Set system navigation and status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.backgroundDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const IWireApp(),
    ),
  );
}

class IWireApp extends StatelessWidget {
  const IWireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iWire Digital',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(displayDuration: Duration(seconds: 3)),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/selection': (context) => const SelectionScreen(),
        '/films': (context) => const MovieScreen(),
        '/home': (context) => const MovieScreen(),
        '/music': (context) => const MusicScreen(),
      },
    );
  }
}
