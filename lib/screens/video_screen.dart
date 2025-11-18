
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
// import 'package:video_player/video_player.dart';
// import 'package:chewie/chewie.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import '../services/socket_service.dart';

// class VideoScreen extends StatefulWidget {
//   static const routeName = '/video';

//   @override
//   _VideoScreenState createState() => _VideoScreenState();
// }

// class _VideoScreenState extends State<VideoScreen> with SingleTickerProviderStateMixin {
//   YoutubePlayerController? ytController;
//   VideoPlayerController? mp4Controller;
//   ChewieController? chewieController;
//   late AnimationController _animationController;
//   late Animation<double> _scaleAnimation;

//   String sourceType = 'mp4';
//   String? ytId;
//   String? mp4Url;
//   bool isInitialized = false;

//   int likes = 0;
//   String connectionStatus = 'disconnected';
//   String tempViewerMsg = '';
//   bool isLikeAnimating = false;
//   late SocketService socket;
// @override
// void initState() {
//   super.initState();
//   _setupAnimations();
//   _setupNotifications();

//   // جلب الـ socket reference من Provider مرة واحدة
//   socket = Provider.of<SocketService>(context, listen: false);

//   // إذا مش متصل، نعمل connect مرة واحدة
//   if (socket.socket == null || socket.socket!.disconnected) {
//     socket.connect();
//   }

//   // تعيين الـ callbacks
//   socket.onConnectionStatus = (st) {
//     if (mounted) setState(() => connectionStatus = st);
//   };

//   socket.onLike = (v) {
//     if (mounted) setState(() => likes = v);
//   };

//   socket.onViewer = (name) {
//     if (mounted) {
//       setState(() => tempViewerMsg = "$name انضم الآن");
//       Future.delayed(Duration(seconds: 3), () {
//         if (mounted) setState(() => tempViewerMsg = "");
//       });
//     }
//   };
// }


//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//   }

//   void _setupNotifications() {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       if (message.notification != null) {
//         _showStyledSnackBar(
//           message.notification!.title ?? "إشعار جديد",
//           message.notification!.body,
//         );
//       }
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen(_navigateFromNotification);

//     FirebaseMessaging.instance.getInitialMessage().then((message) {
//       if (message != null) {
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           _navigateFromNotification(message);
//         });
//       }
//     });
//   }

//   void _showStyledSnackBar(String title, String? body) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(Icons.notifications_active, color: Colors.white),
//             SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
//                   if (body != null) Text(body, style: TextStyle(fontSize: 12)),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         backgroundColor: Theme.of(context).primaryColor,
//         duration: Duration(seconds: 3),
//       ),
//     );
//   }

//   void _navigateFromNotification(RemoteMessage message) {
//     final videoData = message.data;
//     Navigator.pushNamed(
//       context,
//       VideoScreen.routeName,
//       arguments: {
//         'source': videoData['source'],
//         'id': videoData['id'],
//         'url': videoData['url'],
//       },
//     );
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();

//     if (!isInitialized) {
//       final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

//       if (args != null) {
//         sourceType = args['source'] ?? 'mp4';

//         if (sourceType == 'youtube') {
//           ytId = YoutubePlayer.convertUrlToId(args['id'] ?? args['url']) ??
//               args['id'] ??
//               args['url'];
//           _initYouTube(ytId!);
//         } else {
//           mp4Url = args['url'];
//           _initMp4(mp4Url!);
//         }
//       }

//       _setupSocket();
//       isInitialized = true;
//     }
//   }

//   void _setupSocket() {
//     final socket = Provider.of<SocketService>(context, listen: false);
//     socket.connect();

//     socket.onConnectionStatus = (st) {
//       if (mounted) setState(() => connectionStatus = st);
//     };

//     socket.onLike = (v) {
//       if (mounted) setState(() => likes = v);
//     };

//     socket.onViewer = (name) {
//       if (mounted) {
//         setState(() => tempViewerMsg = "$name انضم الآن");
//         Future.delayed(Duration(seconds: 3), () {
//           if (mounted) setState(() => tempViewerMsg = "");
//         });
//       }
//     };
//   }

//   void _initYouTube(String id) {
//     ytController = YoutubePlayerController(
//       initialVideoId: id,
//       flags: YoutubePlayerFlags(
//         autoPlay: true,
//         mute: false,
//         enableCaption: true,
//         disableDragSeek: false,
//         controlsVisibleAtStart: true,
//         isLive: false,
//         forceHD: false,
//       ),
//     );
//   }

//   void _initMp4(String url) {
//     mp4Controller = VideoPlayerController.network(url)
//       ..initialize().then((_) {
//         if (mounted) {
//           chewieController = ChewieController(
//             videoPlayerController: mp4Controller!,
//             autoPlay: true,
//             looping: false,
//             aspectRatio: mp4Controller!.value.aspectRatio,
//             errorBuilder: (context, errorMsg) => _buildErrorWidget(errorMsg),
//           );
//           setState(() {});
//         }
//       }).catchError((error) {
//         if (mounted) {
//           _showStyledSnackBar("خطأ", "فشل تحميل الفيديو");
//         }
//       });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     ytController?.dispose();
//     chewieController?.dispose();
//     mp4Controller?.dispose();
//     super.dispose();
//   }

//   Widget _buildErrorWidget(String error) {
//     return Container(
//       color: Colors.black87,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, color: Colors.red, size: 64),
//             SizedBox(height: 16),
//             Text(
//               "خطأ في تحميل الفيديو",
//               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 error,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.white70, fontSize: 14),
//               ),
//             ),
//             SizedBox(height: 24),
//             ElevatedButton.icon(
//               icon: Icon(Icons.refresh),
//               label: Text("إعادة المحاولة"),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//               onPressed: () {
//                 if (mp4Url != null) _initMp4(mp4Url!);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingShimmer() {
//     return Container(
//       color: Colors.black,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
//             ),
//             SizedBox(height: 24),
//             Text(
//               "جاري تحميل الفيديو...",
//               style: TextStyle(color: Colors.white70, fontSize: 16),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPlayer() {
//     if (sourceType == "youtube") {
//       if (ytController == null) return _buildLoadingShimmer();
//       return YoutubePlayerBuilder(
//         player: YoutubePlayer(
//           controller: ytController!,
//           showVideoProgressIndicator: true,
//           progressIndicatorColor: Theme.of(context).primaryColor,
//           onEnded: (_) => print("YouTube video ended"),
//         ),
//         builder: (context, player) => player,
//       );
//     } else {
//       if (chewieController == null || !mp4Controller!.value.isInitialized) {
//         return _buildLoadingShimmer();
//       }
//       if (mp4Controller!.value.hasError) {
//         return _buildErrorWidget(mp4Controller!.value.errorDescription ?? "خطأ غير معروف");
//       }
//       return Chewie(controller: chewieController!);
//     }
//   }

//   Widget _buildConnectionStatus() {
//     final isConnected = connectionStatus == "connected";
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: isConnected ? Colors.green : Colors.red,
//           width: 1.5,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(
//               color: isConnected ? Colors.green : Colors.red,
//               shape: BoxShape.circle,
//             ),
//           ),
//           SizedBox(width: 8),
//           Text(
//             isConnected ? "متصل" : "غير متصل",
//             style: TextStyle(
//               color: isConnected ? Colors.green : Colors.red,
//               fontWeight: FontWeight.w600,
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLikesCounter() {
//     return AnimatedBuilder(
//       animation: _scaleAnimation,
//       builder: (context, child) {
//         return Transform.scale(
//           scale: isLikeAnimating ? _scaleAnimation.value : 1.0,
//           child: Container(
//             padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.pink.shade400, Colors.red.shade600],
//               ),
//               borderRadius: BorderRadius.circular(25),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.pink.withOpacity(0.3),
//                   blurRadius: 8,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.favorite, color: Colors.white, size: 20),
//                 SizedBox(width: 8),
//                 Text(
//                   "$likes",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildViewerNotification() {
//     return AnimatedOpacity(
//       opacity: tempViewerMsg.isNotEmpty ? 1.0 : 0.0,
//       duration: Duration(milliseconds: 400),
//       child: tempViewerMsg.isNotEmpty
//           ? Container(
//               margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Colors.blue.shade400, Colors.blue.shade600],
//                 ),
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blue.withOpacity(0.3),
//                     blurRadius: 8,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(Icons.person_add, color: Colors.white, size: 20),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       tempViewerMsg,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : SizedBox.shrink(),
//     );
//   }

//   Widget _buildControlButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onPressed,
//     required Color color,
//   }) {
//     return Expanded(
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 4),
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: color,
//             foregroundColor: Colors.white,
//             padding: EdgeInsets.symmetric(vertical: 14),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             elevation: 2,
//           ),
//           onPressed: () {
//             HapticFeedback.lightImpact();
//             onPressed();
//           },
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(icon, size: 24),
//               SizedBox(height: 4),
//               Text(
//                 label,
//                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final socket = Provider.of<SocketService>(context);
//     final theme = Theme.of(context);

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         title: Text("مشغل الفيديو", style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: Colors.deepPurpleAccent,
//       ),
//       body: Column(
//         children: [
//           // Video Player Container
//           Container(
//             height: MediaQuery.of(context).size.height * 0.35,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: Colors.black,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.3),
//                   blurRadius: 10,
//                   offset: Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: _buildPlayer(),
//           ),

//           // Stats Bar
//           Container(
//             padding: EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 5,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildLikesCounter(),
//                 _buildConnectionStatus(),
//               ],
//             ),
//           ),

//           // Viewer Notification
//           _buildViewerNotification(),

//           Spacer(),

//           // Control Buttons
//           Container(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     _buildControlButton(
//                       icon: Icons.play_arrow_rounded,
//                       label: "تشغيل",
//                       color: Colors.green.shade600,
//                       onPressed: () {
//                         if (sourceType == "youtube") {
//                           ytController?.play();
//                         } else {
//                           mp4Controller?.play();
//                         }
//                         socket.sendPlayback("playing");
//                       },
//                     ),
//                     _buildControlButton(
//                       icon: Icons.pause_rounded,
//                       label: "إيقاف",
//                       color: Colors.orange.shade600,
//                       onPressed: () {
//                         if (sourceType == "youtube") {
//                           ytController?.pause();
//                         } else {
//                           mp4Controller?.pause();
//                         }
//                         socket.sendPlayback("paused");
//                       },
//                     ),
//                     _buildControlButton(
//                       icon: Icons.favorite_rounded,
//                       label: "إعجاب",
//                       color: Colors.pink.shade600,
//                       onPressed: () {
//                         socket.emitLike();
//                         setState(() => isLikeAnimating = true);
//                         _animationController.forward().then((_) {
//                           _animationController.reverse();
//                           setState(() => isLikeAnimating = false);
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
// import 'package:video_player/video_player.dart';
// import 'package:chewie/chewie.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import '../services/socket_service.dart';

// class VideoScreen extends StatefulWidget {
//   static const routeName = '/video';

//   const VideoScreen({super.key});

//   @override
//   _VideoScreenState createState() => _VideoScreenState();
// }

// class _VideoScreenState extends State<VideoScreen> with SingleTickerProviderStateMixin {
//   YoutubePlayerController? ytController;
//   VideoPlayerController? mp4Controller;
//   ChewieController? chewieController;
//   late AnimationController _animationController;
//   late Animation<double> _scaleAnimation;

//   String sourceType = 'mp4';
//   String? ytId;
//   String? mp4Url;
//   bool isInitialized = false;

//   int likes = 0;
//   String connectionStatus = 'disconnected';
//   String tempViewerMsg = '';
//   bool isLikeAnimating = false;
//   late SocketService socket;

//   @override
//   void initState() {
//     super.initState();
//     _setupAnimations();
//     _setupNotifications();
    
//     // تأخير تهيئة الـ socket حتى يكون الـ context جاهزاً
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       socket = Provider.of<SocketService>(context, listen: false);
//       _setupSocket();
//     });
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
    
//     // التهيئة من الـ arguments - هذا هو المكان الصحيح
//     if (!isInitialized) {
//       _initializeFromArguments();
//     }
//   }

//   void _initializeFromArguments() {
//     final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
//     if (args != null && !isInitialized) {
//       sourceType = args['source'] ?? 'mp4';

//       if (sourceType == 'youtube') {
//         ytId = YoutubePlayer.convertUrlToId(args['id'] ?? args['url']) ??
//             args['id'] ??
//             args['url'];
//         if (ytId != null && ytId!.isNotEmpty) {
//           _initYouTube(ytId!);
//         }
//       } else {
//         mp4Url = args['url'];
//         if (mp4Url != null && mp4Url!.isNotEmpty) {
//           _initMp4(mp4Url!);
//         }
//       }
      
//       isInitialized = true;
//       if (mounted) setState(() {});
//     }
//   }

//   void _setupSocket() {
//     if (socket.socket == null || socket.socket!.disconnected) {
//       socket.connect();
//     }

//     socket.onConnectionStatus = (st) {
//       if (mounted) setState(() => connectionStatus = st);
//     };

//     socket.onLike = (v) {
//       if (mounted) setState(() => likes = v);
//     };

//     socket.onViewer = (name) {
//       if (mounted) {
//         setState(() => tempViewerMsg = "$name انضم الآن");
//         Future.delayed(Duration(seconds: 3), () {
//           if (mounted) setState(() => tempViewerMsg = "");
//         });
//       }
//     };
//   }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//   }

//   void _setupNotifications() {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       if (message.notification != null) {
//         _showStyledSnackBar(
//           message.notification!.title ?? "إشعار جديد",
//           message.notification!.body,
//         );
//       }
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen(_navigateFromNotification);

//     FirebaseMessaging.instance.getInitialMessage().then((message) {
//       if (message != null) {
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           _navigateFromNotification(message);
//         });
//       }
//     });
//   }

//   void _showStyledSnackBar(String title, String? body) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(Icons.notifications_active, color: Colors.white),
//             SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
//                   if (body != null) Text(body, style: TextStyle(fontSize: 12)),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         backgroundColor: Theme.of(context).primaryColor,
//         duration: Duration(seconds: 3),
//       ),
//     );
//   }

//   void _navigateFromNotification(RemoteMessage message) {
//     final videoData = message.data;
//     final videoId = videoData['video_id'] ?? videoData['id'] ?? videoData['videoId'];
//     final source = videoData['source'] ?? 'youtube';
//     final url = videoData['videoUrl'] ?? videoData['url'] ?? '';

//     if (kDebugMode) {
//       print('Notification data: $videoData');
//     }

//     Navigator.pushNamedAndRemoveUntil(
//       context,
//       VideoScreen.routeName,
//       (route) => false,
//       arguments: {
//         'source': source,
//         'id': videoId,
//         'url': url,
//       },
//     );
//   }

//   void _initYouTube(String id) {
//     ytController = YoutubePlayerController(
//       initialVideoId: id,
//       flags: YoutubePlayerFlags(
//         autoPlay: true,
//         mute: false,
//         enableCaption: true,
//         disableDragSeek: false,
//         controlsVisibleAtStart: true,
//         isLive: false,
//         forceHD: false,
//       ),
//     );
//   }

//   void _initMp4(String url) {
//     mp4Controller = VideoPlayerController.network(url)
//       ..initialize().then((_) {
//         if (mounted) {
//           chewieController = ChewieController(
//             videoPlayerController: mp4Controller!,
//             autoPlay: true,
//             looping: false,
//             aspectRatio: mp4Controller!.value.aspectRatio,
//             errorBuilder: (context, errorMsg) => _buildErrorWidget(errorMsg),
//           );
//           setState(() {});
//         }
//       }).catchError((error) {
//         if (mounted) {
//           _showStyledSnackBar("خطأ", "فشل تحميل الفيديو");
//         }
//       });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     ytController?.dispose();
//     chewieController?.dispose();
//     mp4Controller?.dispose();
//     super.dispose();
//   }

//   Widget _buildErrorWidget(String error) {
//     return Container(
//       color: Colors.black87,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, color: Colors.red, size: 64),
//             SizedBox(height: 16),
//             Text(
//               "خطأ في تحميل الفيديو",
//               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 32),
//               child: Text(
//                 error,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.white70, fontSize: 14),
//               ),
//             ),
//             SizedBox(height: 24),
//             ElevatedButton.icon(
//               icon: Icon(Icons.refresh),
//               label: Text("إعادة المحاولة"),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//               onPressed: () {
//                 if (mp4Url != null) _initMp4(mp4Url!);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingShimmer() {
//     return Container(
//       color: Colors.black,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
//             ),
//             SizedBox(height: 24),
//             Text(
//               "جاري تحميل الفيديو...",
//               style: TextStyle(color: Colors.white70, fontSize: 16),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPlayer() {
//     if (sourceType == "youtube") {
//       if (ytController == null) return _buildLoadingShimmer();
//       return YoutubePlayerBuilder(
//         player: YoutubePlayer(
//           controller: ytController!,
//           showVideoProgressIndicator: true,
//           progressIndicatorColor: Theme.of(context).primaryColor,
//           onEnded: (_) => print("YouTube video ended"),
//         ),
//         builder: (context, player) => player,
//       );
//     } else {
//       if (chewieController == null || !mp4Controller!.value.isInitialized) {
//         return _buildLoadingShimmer();
//       }
//       if (mp4Controller!.value.hasError) {
//         return _buildErrorWidget(mp4Controller!.value.errorDescription ?? "خطأ غير معروف");
//       }
//       return Chewie(controller: chewieController!);
//     }
//   }

//   Widget _buildConnectionStatus() {
//     final isConnected = connectionStatus == "connected";
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: isConnected ? Colors.green : Colors.red,
//           width: 1.5,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(
//               color: isConnected ? Colors.green : Colors.red,
//               shape: BoxShape.circle,
//             ),
//           ),
//           SizedBox(width: 8),
//           Text(
//             isConnected ? "متصل" : "غير متصل",
//             style: TextStyle(
//               color: isConnected ? Colors.green : Colors.red,
//               fontWeight: FontWeight.w600,
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLikesCounter() {
//     return AnimatedBuilder(
//       animation: _scaleAnimation,
//       builder: (context, child) {
//         return Transform.scale(
//           scale: isLikeAnimating ? _scaleAnimation.value : 1.0,
//           child: Container(
//             padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.pink.shade400, Colors.red.shade600],
//               ),
//               borderRadius: BorderRadius.circular(25),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.pink.withOpacity(0.3),
//                   blurRadius: 8,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.favorite, color: Colors.white, size: 20),
//                 SizedBox(width: 8),
//                 Text(
//                   "$likes",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildViewerNotification() {
//     return AnimatedOpacity(
//       opacity: tempViewerMsg.isNotEmpty ? 1.0 : 0.0,
//       duration: Duration(milliseconds: 400),
//       child: tempViewerMsg.isNotEmpty
//           ? Container(
//               margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Colors.blue.shade400, Colors.blue.shade600],
//                 ),
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blue.withOpacity(0.3),
//                     blurRadius: 8,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(Icons.person_add, color: Colors.white, size: 20),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       tempViewerMsg,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : SizedBox.shrink(),
//     );
//   }

//   Widget _buildControlButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onPressed,
//     required Color color,
//   }) {
//     return Expanded(
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 4),
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: color,
//             foregroundColor: Colors.white,
//             padding: EdgeInsets.symmetric(vertical: 14),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             elevation: 2,
//           ),
//           onPressed: () {
//             HapticFeedback.lightImpact();
//             onPressed();
//           },
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(icon, size: 24),
//               SizedBox(height: 4),
//               Text(
//                 label,
//                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final socket = Provider.of<SocketService>(context);
//     final theme = Theme.of(context);

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         title: Text("مشغل الفيديو", style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: Colors.deepPurpleAccent,
//       ),
//       body: Column(
//         children: [
//           // Video Player Container
//           Container(
//             height: MediaQuery.of(context).size.height * 0.35,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: Colors.black,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.3),
//                   blurRadius: 10,
//                   offset: Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: _buildPlayer(),
//           ),

//           // Stats Bar
//           Container(
//             padding: EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 5,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildLikesCounter(),
//                 _buildConnectionStatus(),
//               ],
//             ),
//           ),

//           // Viewer Notification
//           _buildViewerNotification(),

//           Spacer(),

//           // Control Buttons
//           Container(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     _buildControlButton(
//                       icon: Icons.play_arrow_rounded,
//                       label: "تشغيل",
//                       color: Colors.green.shade600,
//                       onPressed: () {
//                         if (sourceType == "youtube") {
//                           ytController?.play();
//                         } else {
//                           mp4Controller?.play();
//                         }
//                         socket.sendPlayback("playing");
//                       },
//                     ),
//                     _buildControlButton(
//                       icon: Icons.pause_rounded,
//                       label: "إيقاف",
//                       color: Colors.orange.shade600,
//                       onPressed: () {
//                         if (sourceType == "youtube") {
//                           ytController?.pause();
//                         } else {
//                           mp4Controller?.pause();
//                         }
//                         socket.sendPlayback("paused");
//                       },
//                     ),
//                     _buildControlButton(
//                       icon: Icons.favorite_rounded,
//                       label: "إعجاب",
//                       color: Colors.pink.shade600,
//                       onPressed: () {
//                         socket.emitLike();
//                         setState(() => isLikeAnimating = true);
//                         _animationController.forward().then((_) {
//                           _animationController.reverse();
//                           setState(() => isLikeAnimating = false);
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/socket_service.dart';

class VideoScreen extends StatefulWidget {
  static const routeName = '/video';

  const VideoScreen({super.key});

  @override
  _VideoScreenState createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> with SingleTickerProviderStateMixin {
  YoutubePlayerController? ytController;
  VideoPlayerController? mp4Controller;
  ChewieController? chewieController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  String sourceType = 'mp4';
  String? ytId;
  String? mp4Url;
  bool isInitialized = false;

  String tempViewerMsg = '';
  bool isLikeAnimating = false;
  bool _isSocketSetup = false; // flag علشان نتأكد إن الـ socket اتعمل setup مرة واحدة

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _setupNotifications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // التهيئة من الـ arguments
    if (!isInitialized) {
      _initializeFromArguments();
    }

    // setup الـ socket أول ما الـ context يبقى جاهز
    if (!_isSocketSetup) {
      _setupSocket();
      _isSocketSetup = true;
    }
  }

  void _initializeFromArguments() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
    if (args != null && !isInitialized) {
      sourceType = args['source'] ?? 'mp4';

      if (sourceType == 'youtube') {
        ytId = YoutubePlayer.convertUrlToId(args['id'] ?? args['url']) ??
            args['id'] ??
            args['url'];
        if (ytId != null && ytId!.isNotEmpty) {
          _initYouTube(ytId!);
        }
      } else {
        mp4Url = args['url'];
        if (mp4Url != null && mp4Url!.isNotEmpty) {
          _initMp4(mp4Url!);
        }
      }
      
      isInitialized = true;
      if (mounted) setState(() {});
    }
  }

  void _setupSocket() {
    final socket = Provider.of<SocketService>(context, listen: false);
    
    // استخدم ensureConnected بدلاً من connect مباشرة
    socket.ensureConnected();

    socket.onConnectionStatus = (st) {
      if (mounted) setState(() {});
    };

    socket.onLike = (v) {
      if (mounted) setState(() {});
    };

    socket.onViewer = (name) {
      if (mounted) {
        setState(() => tempViewerMsg = "$name انضم الآن");
        Future.delayed(Duration(seconds: 3), () {
          if (mounted) setState(() => tempViewerMsg = "");
        });
      }
    };
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  void _setupNotifications() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showStyledSnackBar(
          message.notification!.title ?? "إشعار جديد",
          message.notification!.body,
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen(_navigateFromNotification);

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigateFromNotification(message);
        });
      }
    });
  }

  void _showStyledSnackBar(String title, String? body) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                  if (body != null) Text(body, style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Theme.of(context).primaryColor,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _navigateFromNotification(RemoteMessage message) {
    final videoData = message.data;
    final videoId = videoData['video_id'] ?? videoData['id'] ?? videoData['videoId'];
    final source = videoData['source'] ?? 'youtube';
    final url = videoData['videoUrl'] ?? videoData['url'] ?? '';

    if (kDebugMode) {
      print('Notification data: $videoData');
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      VideoScreen.routeName,
      (route) => false,
      arguments: {
        'source': source,
        'id': videoId,
        'url': url,
      },
    );
  }

  void _initYouTube(String id) {
    ytController = YoutubePlayerController(
      initialVideoId: id,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: true,
        disableDragSeek: false,
        controlsVisibleAtStart: true,
        isLive: false,
        forceHD: false,
      ),
    );
  }

  void _initMp4(String url) {
    mp4Controller = VideoPlayerController.network(url)
      ..initialize().then((_) {
        if (mounted) {
          chewieController = ChewieController(
            videoPlayerController: mp4Controller!,
            autoPlay: true,
            looping: false,
            aspectRatio: mp4Controller!.value.aspectRatio,
            errorBuilder: (context, errorMsg) => _buildErrorWidget(errorMsg),
          );
          setState(() {});
        }
      }).catchError((error) {
        if (mounted) {
          _showStyledSnackBar("خطأ", "فشل تحميل الفيديو");
        }
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    ytController?.dispose();
    chewieController?.dispose();
    mp4Controller?.dispose();
    super.dispose();
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 64),
            SizedBox(height: 16),
            Text(
              "خطأ في تحميل الفيديو",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.refresh),
              label: Text("إعادة المحاولة"),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                if (mp4Url != null) _initMp4(mp4Url!);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
            ),
            SizedBox(height: 24),
            Text(
              "جاري تحميل الفيديو...",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer() {
    if (sourceType == "youtube") {
      if (ytController == null) return _buildLoadingShimmer();
      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: ytController!,
          showVideoProgressIndicator: true,
          progressIndicatorColor: Theme.of(context).primaryColor,
          onEnded: (_) => print("YouTube video ended"),
        ),
        builder: (context, player) => player,
      );
    } else {
      if (chewieController == null || !mp4Controller!.value.isInitialized) {
        return _buildLoadingShimmer();
      }
      if (mp4Controller!.value.hasError) {
        return _buildErrorWidget(mp4Controller!.value.errorDescription ?? "خطأ غير معروف");
      }
      return Chewie(controller: chewieController!);
    }
  }

  Widget _buildConnectionStatus(SocketService socket) {
    // استخدم الـ state من الـ Provider مباشرة
    final isConnected = socket.connectionStatus == "connected";
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isConnected ? Colors.green : Colors.red,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isConnected ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8),
          Text(
            isConnected ? "متصل" : "غير متصل",
            style: TextStyle(
              color: isConnected ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikesCounter(SocketService socket) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isLikeAnimating ? _scaleAnimation.value : 1.0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.pink.shade400, Colors.red.shade600],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  "${socket.likes}", // استخدم الـ likes من الـ Provider
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildViewerNotification() {
    return AnimatedOpacity(
      opacity: tempViewerMsg.isNotEmpty ? 1.0 : 0.0,
      duration: Duration(milliseconds: 400),
      child: tempViewerMsg.isNotEmpty
          ? Container(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person_add, color: Colors.white, size: 20),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tempViewerMsg,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox.shrink(),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
    required SocketService socket,
  }) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            // تأكد من اتصال السوكيت قبل أي action
            socket.ensureConnected();
            onPressed();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final socket = Provider.of<SocketService>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("مشغل الفيديو", style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: Column(
        children: [
          // Video Player Container
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: _buildPlayer(),
          ),

          // Stats Bar
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLikesCounter(socket),
                _buildConnectionStatus(socket),
              ],
            ),
          ),

          // Viewer Notification
          _buildViewerNotification(),

          Spacer(),

          // Control Buttons
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildControlButton(
                      icon: Icons.play_arrow_rounded,
                      label: "تشغيل",
                      color: Colors.green.shade600,
                      onPressed: () {
                        if (sourceType == "youtube") {
                          ytController?.play();
                        } else {
                          mp4Controller?.play();
                        }
                        socket.sendPlayback("playing");
                      },
                      socket: socket,
                    ),
                    _buildControlButton(
                      icon: Icons.pause_rounded,
                      label: "إيقاف",
                      color: Colors.orange.shade600,
                      onPressed: () {
                        if (sourceType == "youtube") {
                          ytController?.pause();
                        } else {
                          mp4Controller?.pause();
                        }
                        socket.sendPlayback("paused");
                      },
                      socket: socket,
                    ),
                    _buildControlButton(
                      icon: Icons.favorite_rounded,
                      label: "إعجاب",
                      color: Colors.pink.shade600,
                      onPressed: () {
                        socket.emitLike();
                        setState(() => isLikeAnimating = true);
                        _animationController.forward().then((_) {
                          _animationController.reverse();
                          setState(() => isLikeAnimating = false);
                        });
                      },
                      socket: socket,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}