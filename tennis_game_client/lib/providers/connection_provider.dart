import 'package:flutter/foundation.dart';
import '../network/websocket_manager.dart';

class ConnectionProvider with ChangeNotifier {
  final WebSocketManager _wsManager = WebSocketManager();
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  void connect() {
    _wsManager.connect();
    _isConnected = true;
    notifyListeners();
  }
}
