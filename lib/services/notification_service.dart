import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:feverdream_frontend/api/parent_api.dart';
import 'package:feverdream_frontend/pages/sensor/child_sensor_detail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Top-level handler — required by FCM for background messages.
/// Must be outside any class.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background message: ${message.messageId}');
}

class NotificationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static StreamSubscription<String>? _tokenRefreshSub;

  /// Guards against initialize() being called more than once per app lifecycle.
  static bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'fever_dream_default',
    'Fever Dream Notifications',
    description: 'Default notification channel for Fever Dream',
    importance: Importance.high,
  );

  /// Call once from main.dart after Firebase.initializeApp().
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permission (Android 13+ needs runtime permission)
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');

    // Create Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Initialize flutter_local_notifications
    const androidInit = AndroidInitializationSettings('@drawable/ic_stat_device_thermostat');

    // Initialize iOS settings
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true
    );


    const initSettings = InitializationSettings(android: androidInit, iOS: darwinInit);
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Log permission outcome clearly
    debugPrint('FCM permission status: ${settings.authorizationStatus}');
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('FCM: notifications denied by user — go to iOS Settings to re-enable');
    }

    // Get and store FCM token, then register it with the backend
    await _saveToken();

    // Listen for token refresh — re-save and re-register with backend
    _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', newToken);
      debugPrint('FCM token refreshed: $newToken');

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      try {
        await ParentApi().updateFcmToken(uid, newToken);
      } catch (e) {
        debugPrint('Failed to update FCM token with backend: $e');
      }
    });

    // Foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Notification tap when app was in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpen);

    // Notification tap that launched the app from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationOpen(initialMessage);
    }
  }

  /// Cancels the FCM token-refresh subscription.
  /// Call this on sign-out so the subscription does not attempt to update
  /// backend tokens for a signed-out user.
  static void cancelSubscriptions() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }

  /// Re-sends the FCM token to the backend. Call this after a parent profile
  /// is created for the first time, since the initial registration attempt
  /// happens before the profile row exists and silently fails.
  static Future<void> uploadFcmToken() => _saveToken();

  static Future<void> _saveToken() async {
    // On iOS, we must wait for the APNS token to be generated first
    if (Platform.isIOS) {
      String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();

      if (apnsToken == null) {
        debugPrint('FCM [iOS]: APNS token null on first attempt, waiting 5s...');
        await Future.delayed(const Duration(seconds: 5));
        apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      }

      if (apnsToken == null) {
        debugPrint('FCM [iOS]: APNS token still null — device may not support push, or entitlement/provisioning is wrong.');
        return;
      }
      debugPrint('FCM [iOS]: APNS token acquired: $apnsToken');
    }
    final token = await FirebaseMessaging.instance.getToken();
    debugPrint('FCM token: $token');
    if (token == null) {
      debugPrint('FCM: getToken() returned null — check Firebase project setup');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token);
    debugPrint('FCM token stored: $token');

    // Register token with backend so the server can send alerts to this device
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await ParentApi().updateFcmToken(uid, token);
      debugPrint('FCM token registered with backend');
    } catch (e) {
      debugPrint('Failed to register FCM token with backend: $e');
    }
  }

  /// Returns true if the current time falls within quiet hours.
  static bool _isQuietHours(SharedPreferences prefs) {
    final raw = prefs.getString('quiet_hours');
    if (raw == null) return false;

    final parts = raw.split(' - ');
    if (parts.length != 2) return false;

    int? parseHour(String s) => int.tryParse(s.split(':')[0]);
    int? parseMin(String s) => int.tryParse(s.split(':')[1]);

    final startH = parseHour(parts[0]);
    final startM = parseMin(parts[0]);
    final endH = parseHour(parts[1]);
    final endM = parseMin(parts[1]);
    if (startH == null || startM == null || endH == null || endM == null) return false;

    final now = DateTime.now();
    final nowMins = now.hour * 60 + now.minute;
    final startMins = startH * 60 + startM;
    final endMins = endH * 60 + endM;

    // Handle overnight range (e.g. 22:00 – 07:00)
    if (startMins > endMins) {
      return nowMins >= startMins || nowMins < endMins;
    }
    return nowMins >= startMins && nowMins < endMins;
  }

  /// Show a local notification only if push_notifications is enabled and
  /// quiet hours are not active.
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final pushEnabled = prefs.getBool('push_notifications') ?? true;

    if (!pushEnabled) {
      debugPrint('Push disabled — suppressing foreground notification');
      return;
    }

    if (_isQuietHours(prefs)) {
      debugPrint('Quiet hours active — suppressing foreground notification');
      return;
    }

    final notification = message.notification;
    if (notification == null) return;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_device_thermostat',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true
        )
      ),
      payload: jsonEncode(message.data),
    );
  }

  static void _navigateToChild(int childId) {
    // Don't navigate if no user is signed in — prevents stale notification
    // routes from bleeding into a new user's session after sign-out.
    if (FirebaseAuth.instance.currentUser == null) return;
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ChildSensorDetailPage(childId: childId, sensorId: 0),
      ),
    );
  }

  static void _handleNotificationOpen(RemoteMessage message) {
    debugPrint('Notification opened: ${message.data}');
    final childId = int.tryParse(message.data['child_id'] ?? '');
    if (childId != null) _navigateToChild(childId);
  }

  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('Local notification tapped, payload: ${response.payload}');
    if (response.payload == null) return;
    try {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      final childId = int.tryParse(data['child_id'] ?? '');
      if (childId != null) _navigateToChild(childId);
    } catch (e) {
      debugPrint('Failed to parse notification payload: $e');
    }
  }
}
