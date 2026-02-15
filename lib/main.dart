import 'package:feverdream_frontend/firebase_options.dart';
import 'package:feverdream_frontend/services/notification_service.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/pages/login.dart';
import 'package:feverdream_frontend/theme/app_theme.dart';
import 'package:feverdream_frontend/theme/font_size_notifier.dart';
import 'package:feverdream_frontend/theme/theme_notifier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (!e.toString().contains('duplicate-app')) {
      rethrow;
    }
  }

  await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeNotifier.instance,
      builder: (context, themeMode, _) {
        return ValueListenableBuilder<FontSizeOption>(
          valueListenable: FontSizeNotifier.instance,
          builder: (context, fontSizeOption, _) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(fontSizeOption.scaleFactor),
              ),
              child: MaterialApp(
                title: 'Fever Dream',
                debugShowCheckedModeBanner: false,
                theme: buildLightTheme(),
                darkTheme: buildDarkTheme(),
                themeMode: themeMode,
                home: StreamBuilder<User?>(
                  stream: FirebaseAuth.instance.authStateChanges(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const LoginPage();
                    }
                    return HomeScreen(key: HomeScreen.navigatorKey);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
