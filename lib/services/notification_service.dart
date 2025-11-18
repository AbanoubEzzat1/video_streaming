
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import '../main.dart';

// class NotificationService {
//   final FirebaseMessaging _fm = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

//   Future<void> init() async {
//     // ---------------- Initialization ----------------
//     const AndroidInitializationSettings androidSettings =
//         AndroidInitializationSettings('@mipmap/ic_launcher');

//     const InitializationSettings initSettings = InitializationSettings(
//       android: androidSettings,
//     );

//     await _fln.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: (NotificationResponse response) {
//         if (response.payload != null && response.payload!.isNotEmpty) {
//           _handleLocalNavigation(response.payload!);
//         }
//       },
//     );

//     // ---------------- Permissions ----------------
//     await _fm.requestPermission();

//     // ---------------- Foreground Message ----------------
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       _showLocalNotification(message);
//     });

//     // ---------------- Background Tap ----------------
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       _handlePushNavigation(message.data);
//     });

//     // ---------------- Terminated State ----------------
//     final initialMessage = await _fm.getInitialMessage();
//     if (initialMessage != null) {
//       Future.delayed(const Duration(milliseconds: 300), () {
//         _handlePushNavigation(initialMessage.data);
//       });
//     }

//     // ---------------- Token ----------------
//     String? token = await _fm.getToken();
//     if (kDebugMode) print("FCM Token: $token");
//   }

//   // ===================================================
//   //               LOCAL NOTIFICATION
//   // ===================================================
//   void _showLocalNotification(RemoteMessage message) {
//     const androidDetails = AndroidNotificationDetails(
//       'video_channel',
//       'Video Notifications',
//       channelDescription: 'Notifications for video activity',
//       importance: Importance.max,
//       priority: Priority.high,
//       playSound: true,
//     );

//     const details = NotificationDetails(android: androidDetails);

//     _fln.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       message.notification?.title ?? 'New Video',
//       message.notification?.body ?? '',
//       details,
//       payload: message.data['video_id'] ??
//           message.data['id'] ??
//           message.data['videoId'] ??
//           '',
//     );
//   }

//   // ===================================================
//   //        NAVIGATION FOR PUSH NOTIFICATIONS
//   // ===================================================
// void _handlePushNavigation(Map<String, dynamic> data) {
//   final videoId = data['video_id'] ?? data['id'] ?? data['videoId'];
//   final source = data['source'] ?? '';
//   final url = data['url'] ?? '';

//   if (source.isEmpty || (videoId == null && url.isEmpty)) {
//     if (kDebugMode) print('Incomplete video data: $data');
//     return;
//   }

//   Future.delayed(const Duration(milliseconds: 200), () {
//     navigatorKey.currentState?.pushNamed(
//       '/video',
//       arguments: {
//         'source': source,
//         'id': videoId,
//         'url': url,
//       },
//     );
//   });
// }


//   // ===================================================
//   //          NAVIGATION FOR LOCAL NOTIFICATIONS
//   // ===================================================
//   void _handleLocalNavigation(String payload) {
//     Future.delayed(const Duration(milliseconds: 200), () {
//       navigatorKey.currentState?.pushNamed(
//         '/video',
//         arguments: {
//           'source': 'youtube',
//           'id': payload,
//           'url': '',
//         },
//       );
//     });
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:video_streaming/screens/video_screen.dart';
import '../main.dart';

class NotificationService {
  final FirebaseMessaging _fm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // ---------------- Initialization ----------------
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _fln.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          _handleLocalNavigation(response.payload!);
        }
      },
    );

    // ---------------- Permissions ----------------
    await _fm.requestPermission();

    // ---------------- Foreground Message ----------------
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    // ---------------- Background Tap ----------------
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handlePushNavigation(message.data);
    });

    // ---------------- Terminated State ----------------
    final initialMessage = await _fm.getInitialMessage();
    if (initialMessage != null) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _handlePushNavigation(initialMessage.data);
      });
    }

    // ---------------- Token ----------------
    String? token = await _fm.getToken();
    if (kDebugMode) print("FCM Token: $token");
  }

  // ===================================================
  //               LOCAL NOTIFICATION
  // ===================================================
  void _showLocalNotification(RemoteMessage message) {
    final data = message.data;
    final videoId = data['video_id'] ?? data['id'] ?? data['videoId'] ?? '';
    final url = data['videoUrl'] ?? data['url'] ?? '';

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
      payload: videoId.isNotEmpty ? videoId : url,
    );
  }

  // ===================================================
  //        NAVIGATION FOR PUSH NOTIFICATIONS
  // ===================================================
  void _handlePushNavigation(Map<String, dynamic> data) {
    final videoId = data['video_id'] ?? data['id'] ?? data['videoId'];
    final source = data['source'] ?? 'youtube';
    final url = data['videoUrl'] ?? data['url'] ?? '';

    if (videoId == null && url.isEmpty) {
      if (kDebugMode) print('Incomplete video data: $data');
      return;
    }

    if (kDebugMode) {
      print('Navigating to video - id: $videoId, source: $source, url: $url');
    }

    Future.delayed(const Duration(milliseconds: 200), () {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        VideoScreen.routeName,
        (route) => false,
        arguments: {
          'source': source,
          'id': videoId,
          'url': url,
        },
      );
    });
  }

  // ===================================================
  //          NAVIGATION FOR LOCAL NOTIFICATIONS
  // ===================================================
  void _handleLocalNavigation(String payload) {
    Future.delayed(const Duration(milliseconds: 200), () {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        VideoScreen.routeName,
        (route) => false,
        arguments: {
          'source': 'youtube',
          'id': payload,
          'url': '',
        },
      );
    });
  }
}