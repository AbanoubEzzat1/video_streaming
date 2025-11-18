import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService with ChangeNotifier {
  IO.Socket? socket;

  Function(String)? onConnectionStatus;
  Function(int)? onLike;
  Function(String)? onViewer;

  void connect() {
    if (socket != null) return;

    socket = IO.io(
      'http://10.0.2.2:3000', 
      IO.OptionBuilder()
      .setTransports(['websocket'])
      .enableAutoConnect()
      .enableReconnection()
      .setReconnectionAttempts(5)
      .setReconnectionDelay(2000)
      .build(),
    );

    socket!.on('connect', (_) {
      if (kDebugMode) {
        print('✅ Socket connected!');
      }
      onConnectionStatus?.call('connected');
    });

    socket!.on('disconnect', (_) {
      if (kDebugMode) {
        print('❌ Socket disconnected');
      }
      onConnectionStatus?.call('disconnected');
    });

    socket!.on('connect_error', (err) {
      if (kDebugMode) {
        print('⚠️ Connection error: $err');
      }
    });

    socket!.on('connect_timeout', (_) {
      if (kDebugMode) {
        print('⚠️ Connection timeout');
      }
    });

    socket!.on('like_update', (data) {
      int likes = data is int ? data : int.tryParse(data.toString()) ?? 0;
      if (kDebugMode) {
        print('❤️ Likes updated: $likes');
      }
      onLike?.call(likes);
    });

    socket!.on('viewer_joined', (data) {
      if (kDebugMode) {
        print('Viewer joined: $data');
      }
      onViewer?.call(data.toString());
    });

    socket!.connect();
  }

  void emitLike() {
    if (kDebugMode) {
      print('💌 Emitting like');
    }
    socket?.emit('like');
  }

  void sendPlayback(String status) {
    if (kDebugMode) {
      print('▶Sending playback status: $status');
    }
    socket?.emit('playback', {'status': status});
  }

  void disposeSocket() {
    if (kDebugMode) {
      print('🛑 Disposing socket');
    }
    socket?.disconnect();
    socket = null;
  }
}
