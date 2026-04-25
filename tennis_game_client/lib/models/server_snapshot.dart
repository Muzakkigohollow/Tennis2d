class BallSnapshot {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final bool active;

  BallSnapshot({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.active,
  });

  factory BallSnapshot.fromJson(Map<String, dynamic> json) {
    return BallSnapshot(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      vx: (json['vx'] as num).toDouble(),
      vy: (json['vy'] as num).toDouble(),
      active: json['active'] as bool? ?? true,
    );
  }
}

class PlayerSnapshot {
  final String id;
  final bool isPlayer1;
  final double x;
  final double y;
  final double vx;
  final double vy;
  final int state;
  final int score;
  final int lastProcessedInput;

  /// State machine fields for full reconciliation (avoids dash/hit/smash glitches).
  final double stateTimer;
  final double dashDirectionX;
  final double dashDirectionY;
  final bool isHitting;
  final bool isSmashing;
  final double hitTimer;

  PlayerSnapshot({
    required this.id,
    required this.isPlayer1,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.state,
    required this.score,
    required this.lastProcessedInput,
    this.stateTimer = 0,
    this.dashDirectionX = 0,
    this.dashDirectionY = 0,
    this.isHitting = false,
    this.isSmashing = false,
    this.hitTimer = 0,
  });

  factory PlayerSnapshot.fromJson(String id, Map<String, dynamic> json) {
    return PlayerSnapshot(
      id: id,
      isPlayer1: json['isPlayer1'] as bool,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      vx: (json['vx'] as num).toDouble(),
      vy: (json['vy'] as num).toDouble(),
      state: json['state'] as int? ?? 0,
      score: json['score'] as int? ?? 0,
      lastProcessedInput: json['lastProcessedInput'] as int? ?? 0,
      stateTimer: (json['stateTimer'] as num?)?.toDouble() ?? 0,
      dashDirectionX: (json['dashDirectionX'] as num?)?.toDouble() ?? 0,
      dashDirectionY: (json['dashDirectionY'] as num?)?.toDouble() ?? 0,
      isHitting: json['isHitting'] as bool? ?? false,
      isSmashing: json['isSmashing'] as bool? ?? false,
      hitTimer: (json['hitTimer'] as num?)?.toDouble() ?? 0,
    );
  }
}

class ServerSnapshot {
  final int serverTick;
  final BallSnapshot ball;
  final List<PlayerSnapshot> players;
  final String roomState;

  ServerSnapshot({
    required this.serverTick,
    required this.ball,
    required this.players,
    required this.roomState,
  });

  factory ServerSnapshot.fromJson(Map<String, dynamic> payload) {
    final state = payload['state'] as Map<String, dynamic>;
    final playersJson = state['players'] as Map<String, dynamic>;

    final players = <PlayerSnapshot>[];
    playersJson.forEach((id, p) {
      players.add(
        PlayerSnapshot.fromJson(id, p as Map<String, dynamic>),
      );
    });

    return ServerSnapshot(
      serverTick: payload['serverTick'] as int? ?? 0,
      ball: BallSnapshot.fromJson(state['ball'] as Map<String, dynamic>),
      players: players,
      roomState: state['state'] as String? ?? 'WAITING',
    );
  }
}

