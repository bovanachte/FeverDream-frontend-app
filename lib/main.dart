import 'dart:convert';

import 'package:feverdream_frontend/config/api_config.dart';
import 'package:feverdream_frontend/firebase_options.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/pages/login.dart';
import 'package:feverdream_frontend/pages/onboarding_page.dart';
import 'package:feverdream_frontend/services/notification_service.dart';
import 'package:feverdream_frontend/theme/app_theme.dart';
import 'package:feverdream_frontend/theme/color_palette.dart';
import 'package:feverdream_frontend/theme/color_palette_notifier.dart';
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
  await ColorPaletteNotifier.load();
  await TemperatureUnitNotifier.load();
  await FontSizeNotifier.load();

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
        return ValueListenableBuilder<ColorPalette>(
          valueListenable: ColorPaletteNotifier.instance,
          builder: (context, palette, _) {
            return ValueListenableBuilder<FontSizeOption>(
              valueListenable: FontSizeNotifier.instance,
              builder: (context, fontSizeOption, _) {
                return MaterialApp(
                  title: 'Fever Dream',
                  debugShowCheckedModeBanner: false,
                  navigatorKey: NotificationService.navigatorKey,
                  theme: buildLightTheme(palette),
                  darkTheme: buildDarkTheme(palette),
                  themeMode: themeMode,
                  builder: (context, child) {
                    // Keep status bar icons in sync with the active theme.
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    SystemChrome.setSystemUIOverlayStyle(
                      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
                    );
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(fontSizeOption.scaleFactor),
                      ),
                      child: child!,
                    );
                  },
                  home: const _AuthGate(),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Listens to auth state and runs the onboarding check exactly once per
/// unique user UID. Caching the future prevents re-runs when Firebase
/// emits multiple auth events for the same signed-in user on startup.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  String? _checkedUid;
  Future<bool>? _checkFuture;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData) {
          // User signed out — clear cache so next login runs a fresh check
          _checkedUid = null;
          _checkFuture = null;
          return const LoginPage();
        }
        final user = snapshot.data!;
        if (_checkedUid != user.uid) {
          _checkedUid = user.uid;
          _checkFuture = _initAndCheckChildren(user.uid);
        }
        return FutureBuilder<bool>(
          future: _checkFuture,
          builder: (context, onboardingSnapshot) {
            if (onboardingSnapshot.connectionState == ConnectionState.waiting) {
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
    );
  }
}
