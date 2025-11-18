

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService with ChangeNotifier {
  IO.Socket? socket;
  bool _isConnecting = false;
  
  int _likes = 0;
  String _connectionStatus = 'disconnected';

  Function(String)? onConnectionStatus;
  Function(int)? onLike;
  Function(String)? onViewer;

  int get likes => _likes;
  String get connectionStatus => _connectionStatus;

  void connect() {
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
      
      _isConnecting = false;
      _connectionStatus = 'connected';
      onConnectionStatus?.call('connected');
      notifyListeners();
    });

    socket!.on('disconnect', (_) {
     
      _isConnecting = false;
      _connectionStatus = 'disconnected';
      onConnectionStatus?.call('disconnected');
      notifyListeners();
      
      Future.delayed(Duration(seconds: 2), () {
        if (socket != null && !socket!.connected && !_isConnecting) {
        
          connect();
        }
      });
    });

    socket!.on('reconnect', (_) {
      
      _isConnecting = false;
      _connectionStatus = 'connected';
      onConnectionStatus?.call('connected');
      notifyListeners();
    });

    socket!.on('reconnect_attempt', (_) {
    
      _isConnecting = true;
    });

    socket!.on('connect_error', (err) {
      
      _isConnecting = false;
      _connectionStatus = 'error';
      onConnectionStatus?.call('error');
      notifyListeners();
    });

    socket!.on('connect_timeout', (_) {
   
      _isConnecting = false;
    });

    socket!.on('like_update', (data) {
      _likes = data is int ? data : int.tryParse(data.toString()) ?? 0;
     
      onLike?.call(_likes);
      notifyListeners();
    });

    socket!.on('viewer_joined', (data) {
      if (kDebugMode) {
        print('Viewer joined: $data');
      }
      onViewer?.call(data.toString());
    });

    socket!.connect();
  }

  void ensureConnected() {
    if (socket == null || (!socket!.connected && !_isConnecting)) {
      
      connect();
    }
  }

  void emitLike() {
    ensureConnected();
    
    socket?.emit('like');
  }

  void sendPlayback(String status) {
    ensureConnected();
   
    socket?.emit('playback', {'status': status});
  }

  void disposeSocket() {
   
    _isConnecting = false;
    socket?.disconnect();
    socket?.clearListeners();
    socket = null;
  }

  bool get isConnected => socket?.connected ?? false;
  bool get isConnecting => _isConnecting;
}