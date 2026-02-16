import 'package:feverdream_frontend/firebase_options.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/pages/login.dart';
import 'package:feverdream_frontend/theme/app_theme.dart';
import 'package:feverdream_frontend/theme/font_size_notifier.dart';
import 'package:feverdream_frontend/theme/theme_notifier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable status bar on all platforms
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (!e.toString().contains('duplicate-app')) {
      rethrow;
    }
  }

  // Don't initialize notifications until after login to avoid interference
  // NotificationService will be initialized after successful authentication
  // await NotificationService.initialize();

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
            return MaterialApp(
              title: 'Fever Dream',
              debugShowCheckedModeBanner: false,
              theme: buildLightTheme(),
              darkTheme: buildDarkTheme(),
              themeMode: themeMode,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(fontSizeOption.scaleFactor),
                  ),
                  child: child!,
                );
              },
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
            );
          },
        );
      },
    );
  }
}
