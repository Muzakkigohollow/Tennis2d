import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/server_snapshot.dart';
import '../network/websocket_manager.dart';

class GameSessionProvider with ChangeNotifier {
  GameSessionProvider();

  static const int maxSnapshots = 5;

  final WebSocketManager _ws = WebSocketManager();
  final List<ServerSnapshot> _snapshotBuffer = [];

  String? _myPlayerId;
  String? get myPlayerId => _myPlayerId;

  /// Read-only access to the snapshot buffer for interpolation.
  List<ServerSnapshot> get snapshots => List.unmodifiable(_snapshotBuffer);

  /// Latest snapshot; compatible with existing code.
  ServerSnapshot? get latestSnapshot =>
      _snapshotBuffer.isNotEmpty ? _snapshotBuffer.last : null;

  void addSnapshot(ServerSnapshot snapshot) {
    _snapshotBuffer.add(snapshot);
    _snapshotBuffer.sort((a, b) => a.serverTick.compareTo(b.serverTick));
    while (_snapshotBuffer.length > maxSnapshots) {
      _snapshotBuffer.removeAt(0);
    }
    notifyListeners();
  }

  bool _connected = false;
  bool get isConnected => _connected;

  /// Begin websocket connection and ask the server to join a room.
  /// JOIN_ROOM is sent only after the connection is fully established.
  Future<void> connectAndJoin() async {
    if (_connected) return;

    await _ws.connect();
    _connected = true;
    notifyListeners();

    _ws.stream.listen(
      _onRawMessage,
      onDone: () {
        _connected = false;
        _ws.markDisconnected();
        notifyListeners();
      },
      onError: (Object e, StackTrace st) {
        debugPrint('WebSocket error: $e');
        _connected = false;
        _ws.markDisconnected();
        notifyListeners();
      },
    );

    _ws.send(
      jsonEncode(
        {
          'type': 'JOIN_ROOM',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'payload': <String, dynamic>{},
        },
      ),
    );
  }

  void disconnect() {
    if (!_connected) return;
    _connected = false;
    _ws.disconnect();
  }

  void _onRawMessage(dynamic data) {
    if (data is! String) return;

    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final type = msg['type'] as String? ?? '';
    final payload = msg['payload'] as Map<String, dynamic>? ?? {};

    switch (type) {
      case 'CONNECTED':
        _handleConnected(payload);
        break;
      case 'ROOM_JOINED':
        // Room id available in payload['roomId'] if needed later.
        break;
      case 'GAME_STATE':
        _handleGameState(payload);
        break;
      default:
        break;
    }
  }

  void _handleConnected(Map<String, dynamic> payload) {
    _myPlayerId = payload['playerId'] as String?;
    debugPrint('Connected as player $_myPlayerId');
  }

  void _handleGameState(Map<String, dynamic> payload) {
    addSnapshot(ServerSnapshot.fromJson(payload));
  }

  /// Send a normalized PLAYER_INPUT payload to the server.
  void sendPlayerInput(Map<String, dynamic> input) {
    if (!_connected) return;

    _ws.send(
      jsonEncode(
        {
          'type': 'PLAYER_INPUT',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'payload': input,
        },
      ),
    );
  }
}

