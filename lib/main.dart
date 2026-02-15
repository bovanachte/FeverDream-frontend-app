import 'package:feverdream_frontend/firebase_options.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/pages/login.dart';
import 'package:feverdream_frontend/theme/app_theme.dart';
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

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeNotifier.instance,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Fever Dream',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: themeMode,
          // navigatorKey optioneel; alleen nodig als je van buitenaf wilt navigeren
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // Als er GEEN user is (eerste start, of uitgelogd) -> LoginPage
              if (!snapshot.hasData) {
                return const LoginPage();
              }

              // Als er wél een user is -> HomeScreen
              return HomeScreen(key: HomeScreen.navigatorKey);
            },
          ),
        );
      },
    );
  }
}
