import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService{
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  late IO.Socket socket;

  SocketService._internal();

  Future<void> connect({required String userId}) async {
    socket = IO.io(
      'http://10.0.2.2:3000', // localhost cho Android emulator
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setQuery({'userId': userId})
          .build(),
    );

    socket.connect();

    socket.onConnect((_) {
      print('🔌 Socket connected');
    });

    socket.onDisconnect((_) {
      print('❌ Socket disconnected');
    });

    socket.onError((data) {
      print('⚠️ Socket error: $data');
    });
  }

  void sendMessage(Map<String, dynamic> messageMap) {
    socket.emit('send_message', messageMap);
  }

  void onMessageReceived(Function(Map<String, dynamic>) callback) {
    socket.on('receive_message', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}