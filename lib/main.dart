// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:provider/provider.dart';

// import 'package:video_streaming/firebase_options.dart';
// import 'services/notification_service.dart';
// import 'services/socket_service.dart';
// import 'screens/home_screen.dart';
// import 'screens/video_screen.dart';

// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   if (kDebugMode) {
//     print('Handling a background message: ${message.messageId}');
//   }
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

//   await FirebaseMessaging.instance.setAutoInitEnabled(true);

//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//   await NotificationService().init();

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => SocketService()),
//       ],
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         navigatorKey: navigatorKey, 
//         title: 'Video Streaming',
//         theme: ThemeData(primarySwatch: Colors.blue),
//         routes: {
//           '/': (_) =>  HomeScreen(),
//           VideoScreen.routeName: (_) =>  VideoScreen(),
//         },
//       ),
//     );
//   }
// }



import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';

import 'package:video_streaming/firebase_options.dart';
import 'services/notification_service.dart';
import 'services/socket_service.dart';
import 'screens/home_screen.dart';
import 'screens/video_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    print('Handling a background message: ${message.messageId}');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseMessaging.instance.setAutoInitEnabled(true);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SocketService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey, 
        title: 'Video Streaming',
        theme: ThemeData(primarySwatch: Colors.blue),
        routes: {
          '/': (_) => const HomeScreen(),
          VideoScreen.routeName: (_) => const VideoScreen(),
        },
      ),
    );
  }
}