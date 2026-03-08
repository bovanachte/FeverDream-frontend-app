import 'dart:convert';

import 'package:feverdream_frontend/config/api_config.dart';
import 'package:feverdream_frontend/firebase_options.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/pages/login.dart';
import 'package:feverdream_frontend/pages/onboarding_page.dart';
import 'package:feverdream_frontend/services/notification_service.dart';
import 'package:feverdream_frontend/theme/app_theme.dart';
import 'package:feverdream_frontend/theme/font_size_notifier.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:feverdream_frontend/theme/theme_notifier.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable status bar on all platforms
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ThemeNotifier.load();
  await TemperatureUnitNotifier.load();

  // Don't initialize notifications until after login to avoid interference
  // NotificationService will be initialized after successful authentication
  // await NotificationService.initialize();

  runApp(const MyApp());
}

/// Initializes push notifications and checks whether the parent profile
/// has at least one child. Returns false if the profile doesn't exist or
/// has no children.
Future<bool> _initAndCheckChildren(String userId) async {
  await NotificationService.initialize();
  return _hasChildren(userId);
}

Future<bool> _hasChildren(String userId) async {
  try {
    final profileRes = await http.get(
      Uri.parse("$kBackendBaseUrl/parents/profile/$userId"),
    );
    // check if the parent profile exists first
    if (profileRes.statusCode != 200) {
      return false;
    } 
    final data = jsonDecode(profileRes.body) as Map<String, dynamic>;
    final parentId = data["id"] as int?;

    if (parentId == null) {
      return false;
    } 

    // then check if any children exist for that parent
    final childrenRes = await http.get(
      Uri.parse("$kBackendBaseUrl/children/parents/$parentId/children"),
    );
    if (childrenRes.statusCode != 200) {
      return false;
    } 

    final children = jsonDecode(childrenRes.body);
    return children is List && children.isNotEmpty;
  } catch (_) {
    return false;
  }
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
                  final user = snapshot.data!;
                  return FutureBuilder<bool>(
                    future: _initAndCheckChildren(user.uid),
                    builder: (context, onboardingSnapshot) {
                      if (onboardingSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (onboardingSnapshot.data == true) {
                        return HomeScreen(key: HomeScreen.navigatorKey);
                      }
                      return OnboardingPage(userId: user.uid);
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
