import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'constants.dart';
import 'providers/theme_provider.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/newsfeed_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          ThemeProvider()
            ..loadThemePreference(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeProvider themeProvider =
        context.watch<ThemeProvider>();

    return ScreenUtilInit(
      designSize: const Size(412, 715),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner:
              false,
          title: 'Glyza Facebook',
          themeMode:
              themeProvider.isDarkMode
                  ? ThemeMode.dark
                  : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            brightness:
                Brightness.light,
            colorScheme:
                ColorScheme.fromSeed(
              seedColor:
                  FB_DARK_PRIMARY,
              brightness:
                  Brightness.light,
            ),
            scaffoldBackgroundColor:
                Colors.white,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness:
                Brightness.dark,
            colorScheme:
                ColorScheme.fromSeed(
              seedColor:
                  FB_DARK_PRIMARY,
              brightness:
                  Brightness.dark,
            ),
          ),
          initialRoute: '/splash',
          routes: {
            '/splash': (context) =>
                const SplashScreen(),
            '/newsfeed': (context) =>
                const NewsFeedScreen(),
            '/home': (context) =>
                const HomeScreen(
              userName: '',
            ),
            '/detail': (context) =>
                const DetailScreen(
              userName: '',
              postContent: '',
              date: '',
            ),
            '/notification': (context) =>
                const NotificationScreen(),
            '/login': (context) =>
                const LogInScreen(),
            '/register': (context) =>
                const RegisterScreen(),
            '/settings': (context) =>
                const SettingsScreen(),
          },
        );
      },
    );
  }
}