import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  String? _userId;
  bool _isConnecting = false;

  void connect(String userId, String baseUrl) {
    if (_isConnecting || (_socket?.connected ?? false)) {
      return;
    }

    _isConnecting = true;
    _userId = userId;
    
    // Disconnect existing socket if any
    _socket?.dispose();
    
    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1000)
          .setQuery({'userId': userId})
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnecting = false;
    });

    _socket!.onDisconnect((reason) {
      _isConnecting = false;
    });

    _socket!.onConnectError((error) {
      _isConnecting = false;
    });

    _socket!.onError((error) {
      // Error handling
    });

    _socket!.onReconnect((attempt) {
      // Reconnecting
    });

    _socket!.onReconnectError((error) {
      // Reconnection error
    });

    _socket!.onReconnectFailed((_) {
      // Reconnection failed
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void sendMessage({
    required String conversationId,
    required String content,
    required String type,
    required String senderId,
  }) {
    if (_socket == null || !(_socket!.connected)) {
      return;
    }

    final messageData = {
      'conversationId': conversationId,
      'content': content,
      'type': type,
      'senderId': senderId,
    };

    _socket!.emit('sendMessage', messageData);
  }

  void onNewMessage(Function(dynamic) callback) {
    _socket?.on('newMessage', callback);
  }

  void markAsRead({required String messageId, required String userId}) {
    _socket?.emit('markAsRead', {
      'messageId': messageId,
      'userId': userId,
    });
  }

  void sendTyping({
    required String conversationId,
    required String userId,
    required bool isTyping,
  }) {
    _socket?.emit('typing', {
      'conversationId': conversationId,
      'userId': userId,
      'isTyping': isTyping,
    });
  }

  void onTyping(String conversationId, Function(dynamic) callback) {
    _socket?.on('typing:$conversationId', callback);
  }

  void removeListener(String event) {
    _socket?.off(event);
  }

  bool get isConnected => _socket?.connected ?? false;
}
