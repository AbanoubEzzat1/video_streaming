// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../main.dart';

class NotificationService {
  final FirebaseMessaging _fm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _fln.initialize(initSettings,
        onDidReceiveNotificationResponse: (payload) {
      if (payload != null) _handleNavigation(payload.payload ?? '');
    });

    await _fm.requestPermission();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationNavigation(message.data);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationNavigation(initialMessage.data);
    }

    String? token = await _fm.getToken();
    if (kDebugMode) {
      print("FCM Token: $token");
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    const androidDetails = AndroidNotificationDetails(
      'video_channel',
      'Video Notifications',
      channelDescription: 'Notifications for video activity',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    const details = NotificationDetails(android: androidDetails);

    _fln.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      message.notification?.title ?? 'New Video',
      message.notification?.body ?? '',
      details,
      payload: message.data['video_id'] ?? '',
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final id = data['video_id'];
    if (id != null) {
      navigatorKey.currentState?.pushNamed(
        '/video',
        arguments: {
          'source': data['source'] ?? 'youtube',
          'id': id,
          'url': data['url'] ?? '',
        },
      );
    }
  }

  void _handleNavigation(String payload) {
    if (payload.isNotEmpty) {
      navigatorKey.currentState?.pushNamed(
        '/video',
        arguments: {
          'id': payload,
          'source': 'youtube',
          'url': '',
        },
      );
    }
  }
}
