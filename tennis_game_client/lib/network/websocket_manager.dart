import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../config/game_config.dart';

class WebSocketManager {
  WebSocketChannel? _channel;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  final List<String> _pendingMessages = [];

  /// Connect and wait until the WebSocket handshake is complete.
  /// Completes when the connection is open and ready to send.
  Future<void> connect() async {
    if (_isConnected) return;
    try {
      _channel = WebSocketChannel.connect(Uri.parse(GameConfig.serverUrl));
      await _channel!.ready;
      _isConnected = true;
      debugPrint('Connected to ${GameConfig.serverUrl}');
      _flushPendingMessages();
    } catch (e) {
      debugPrint('Connection error: $e');
      _isConnected = false;
      rethrow;
    }
  }

  /// Wait until the connection is open. No-op if already connected.
  Future<void> waitUntilConnected() async {
    if (_isConnected) return;
    await connect();
  }

  void disconnect() {
    _isConnected = false;
    _pendingMessages.clear();
    _channel?.sink.close(status.goingAway);
    _channel = null;
  }

  Stream get stream => _channel?.stream ?? Stream.empty();

  void send(String message) {
    if (!_isConnected || _channel == null) {
      _pendingMessages.add(message);
      return;
    }
    _channel!.sink.add(message);
  }

  void _flushPendingMessages() {
    if (_channel == null) return;
    for (final msg in _pendingMessages) {
      _channel!.sink.add(msg);
    }
    _pendingMessages.clear();
  }

  /// Called when the remote closes the connection (e.g. server restart).
  void markDisconnected() {
    _isConnected = false;
    _channel = null;
  }
}
