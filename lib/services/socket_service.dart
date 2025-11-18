// import 'package:flutter/foundation.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;

// class SocketService with ChangeNotifier {
//   IO.Socket? socket;

//   Function(String)? onConnectionStatus;
//   Function(int)? onLike;
//   Function(String)? onViewer;

//   void connect() {
//     if (socket != null) return;

//     socket = IO.io(
//       'http://10.0.2.2:3000', 
//       IO.OptionBuilder()
//       .setTransports(['websocket'])
//       .enableAutoConnect()
//       .enableReconnection()
//       .setReconnectionAttempts(5)
//       .setReconnectionDelay(2000)
//       .build(),
//     );

//     socket!.on('connect', (_) {
//       if (kDebugMode) {
//         print('✅ Socket connected!');
//       }
//       onConnectionStatus?.call('connected');
//     });

//     socket!.on('disconnect', (_) {
//       if (kDebugMode) {
//         print('❌ Socket disconnected');
//       }
//       onConnectionStatus?.call('disconnected');
//     });

//     socket!.on('connect_error', (err) {
//       if (kDebugMode) {
//         print('⚠️ Connection error: $err');
//       }
//     });

//     socket!.on('connect_timeout', (_) {
//       if (kDebugMode) {
//         print('⚠️ Connection timeout');
//       }
//     });

//     socket!.on('like_update', (data) {
//       int likes = data is int ? data : int.tryParse(data.toString()) ?? 0;
//       if (kDebugMode) {
//         print('❤️ Likes updated: $likes');
//       }
//       onLike?.call(likes);
//     });

//     socket!.on('viewer_joined', (data) {
//       if (kDebugMode) {
//         print('Viewer joined: $data');
//       }
//       onViewer?.call(data.toString());
//     });

//     socket!.connect();
//   }

//   void emitLike() {
//     if (kDebugMode) {
//       print('💌 Emitting like');
//     }
//     socket?.emit('like');
//   }

//   void sendPlayback(String status) {
//     if (kDebugMode) {
//       print('▶Sending playback status: $status');
//     }
//     socket?.emit('playback', {'status': status});
//   }

//   void disposeSocket() {
//     if (kDebugMode) {
//       print('🛑 Disposing socket');
//     }
//     socket?.disconnect();
//     socket = null;
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService with ChangeNotifier {
  IO.Socket? socket;
  bool _isConnecting = false;
  
  // نخزن الـ state هنا في الـ Provider
  int _likes = 0;
  String _connectionStatus = 'disconnected';

  Function(String)? onConnectionStatus;
  Function(int)? onLike;
  Function(String)? onViewer;

  // جيتير للـ state
  int get likes => _likes;
  String get connectionStatus => _connectionStatus;

  void connect() {
    // إذا Socket متصل أو في حالة اتصال، ما نعملش حاجة
    if (socket != null && (socket!.connected || _isConnecting)) {
      return;
    }

    _isConnecting = true;

    socket = IO.io(
      'http://10.0.2.2:3000', 
      IO.OptionBuilder()
      .setTransports(['websocket'])
      .enableAutoConnect()
      .enableReconnection()
      .setReconnectionAttempts(10)
      .setReconnectionDelay(1000)
      .setTimeout(5000)
      .build(),
    );

    socket!.on('connect', (_) {
      if (kDebugMode) {
        print('✅ Socket connected!');
      }
      _isConnecting = false;
      _connectionStatus = 'connected';
      onConnectionStatus?.call('connected');
      notifyListeners();
    });

    socket!.on('disconnect', (_) {
      if (kDebugMode) {
        print('❌ Socket disconnected');
      }
      _isConnecting = false;
      _connectionStatus = 'disconnected';
      onConnectionStatus?.call('disconnected');
      notifyListeners();
      
      // حاول إعادة الاتصال بعد فترة
      Future.delayed(Duration(seconds: 2), () {
        if (socket != null && !socket!.connected && !_isConnecting) {
          if (kDebugMode) {
            print('🔄 Attempting to reconnect...');
          }
          connect();
        }
      });
    });

    socket!.on('reconnect', (_) {
      if (kDebugMode) {
        print('🔄 Socket reconnected!');
      }
      _isConnecting = false;
      _connectionStatus = 'connected';
      onConnectionStatus?.call('connected');
      notifyListeners();
    });

    socket!.on('reconnect_attempt', (_) {
      if (kDebugMode) {
        print('🔄 Reconnection attempt...');
      }
      _isConnecting = true;
    });

    socket!.on('connect_error', (err) {
      if (kDebugMode) {
        print('⚠️ Connection error: $err');
      }
      _isConnecting = false;
      _connectionStatus = 'error';
      onConnectionStatus?.call('error');
      notifyListeners();
    });

    socket!.on('connect_timeout', (_) {
      if (kDebugMode) {
        print('⚠️ Connection timeout');
      }
      _isConnecting = false;
    });

    socket!.on('like_update', (data) {
      _likes = data is int ? data : int.tryParse(data.toString()) ?? 0;
      if (kDebugMode) {
        print('❤️ Likes updated: $_likes');
      }
      onLike?.call(_likes);
      notifyListeners(); // مهم: نعمل notify علشان الـ UI يتupdate
    });

    socket!.on('viewer_joined', (data) {
      if (kDebugMode) {
        print('Viewer joined: $data');
      }
      onViewer?.call(data.toString());
    });

    socket!.connect();
  }

  // دالة جديدة للتحقق من حالة الاتصال وإعادة الاتصال إذا needed
  void ensureConnected() {
    if (socket == null || (!socket!.connected && !_isConnecting)) {
      if (kDebugMode) {
        print('🔄 Ensuring socket connection...');
      }
      connect();
    }
  }

  void emitLike() {
    ensureConnected();
    if (kDebugMode) {
      print('💌 Emitting like');
    }
    socket?.emit('like');
  }

  void sendPlayback(String status) {
    ensureConnected();
    if (kDebugMode) {
      print('▶️ Sending playback status: $status');
    }
    socket?.emit('playback', {'status': status});
  }

  void disposeSocket() {
    if (kDebugMode) {
      print('🛑 Disposing socket');
    }
    _isConnecting = false;
    socket?.disconnect();
    socket?.clearListeners();
    socket = null;
  }

  // دالة مساعدة للتحقق من حالة الاتصال
  bool get isConnected => socket?.connected ?? false;
  bool get isConnecting => _isConnecting;
}