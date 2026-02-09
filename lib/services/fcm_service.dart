import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../firebase_options.dart';
import '../model/notification_log.dart';
import '../screens/navigation_screen.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import 'notification_log_service.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();

  factory FCMService() => _instance;

  FCMService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  // ---------------- INIT ----------------

  Future<void> init(BuildContext context) async {
    await _requestPermission();
    await _initLocalNotification();
    await _getToken();
    _listenForeground();
    _listenNotificationTap(context);
    await _handleTerminatedState(context);
  }

  // ---------------- Permission ----------------

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('🔔 Permission: ${settings.authorizationStatus}');
  }

  // ---------------- Token ----------------

  Future<void> _getToken() async {
    final token = await _messaging.getToken();

    debugPrint('🔥 FCM Token: $token');

    if (token != null) {
      await SecureStorageUtil.writeString(SecureStorageKeys.firebase, token);
    }

    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('♻️ Token refreshed: $newToken');

      await SecureStorageUtil.writeString(SecureStorageKeys.firebase, newToken);
    });
  }

  // ---------------- Foreground ----------------

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📩 Foreground message received');

      final notification = message.notification;
      if (notification != null) {
        _showLocalNotification(notification, message.data);
      }
    });
  }

  // ---------------- Tap Notification ----------------

  void _listenNotificationTap(BuildContext context) {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📲 Notification tapped (background)');
      _handleNavigation(context, message.data);
    });
  }

  Future<void> _handleTerminatedState(BuildContext context) async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      debugPrint('🚀 Opened from terminated state');
      _handleNavigation(context, message.data);
    }
  }

  // ---------------- Navigation ----------------

  void _handleNavigation(BuildContext context, Map<String, dynamic> data) {
    if (data['type'] == 'report') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => NavigationScreen(currentPageIndex: 1),
        ),
      );
    }
  }

  // ---------------- Local Notification ----------------

  Future<void> _initLocalNotification() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _local.initialize(settings: initSettings);

    // 🔥 CREATE NOTIFICATION CHANNEL (สำคัญมาก)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'watch_city_channel', // ต้องตรงกับ show()
      'Watch City Notification',
      description: 'Notification for Watch City app',
      importance: Importance.max,
    );

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    debugPrint('✅ Notification channel created');
  }

  Future<void> _showLocalNotification(
    RemoteNotification notification,
    Map<String, dynamic> data,
  ) async {
    final log = NotificationLog(
      title: notification.title ?? '',
      body: notification.body ?? '',
      data: data,
      time: DateTime.now(),
    );

    await NotificationLogService.save(log);

    const androidDetails = AndroidNotificationDetails(
      'watch_city_channel',
      'Watch City Notification',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _local.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: jsonEncode(data),
    );
  }
}

// ---------------- Background Handler ----------------

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('🌙 Background message: ${message.messageId}');
}
