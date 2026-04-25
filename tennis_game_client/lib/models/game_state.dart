class BallState {
  final double x;
  final double y;
  final double vx;
  final double vy;

  BallState({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
  });

  factory BallState.fromJson(Map<String, dynamic> json) {
    return BallState(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      vx: (json['vx'] as num).toDouble(),
      vy: (json['vy'] as num).toDouble(),
    );
  }
}

class PlayerState {
  final double y;
  final int score;
  final int inputSequenceNumber;

  PlayerState({
    required this.y,
    required this.score,
    required this.inputSequenceNumber,
  });

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    return PlayerState(
      y: (json['y'] as num).toDouble(),
      score: json['score'] as int? ?? 0,
      inputSequenceNumber: json['input_sequence_number'] as int? ?? (json['inputSequenceNumber'] as int? ?? 0),
    );
  }
}

class GameState {
  final int tick;
  final BallState ball;
  final PlayerState player1;
  final PlayerState player2;
  final bool isGameOver;
  final int winner;

  GameState({
    required this.tick,
    required this.ball,
    required this.player1,
    required this.player2,
    this.isGameOver = false,
    this.winner = 0,
  });

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      tick: json['tick'] as int? ?? 0,
      ball: BallState.fromJson(json['ball'] as Map<String, dynamic>),
      player1: PlayerState.fromJson(json['player1'] as Map<String, dynamic>),
      player2: PlayerState.fromJson(json['player2'] as Map<String, dynamic>),
      isGameOver: json['is_game_over'] as bool? ?? false,
      winner: json['winner'] as int? ?? 0,
    );
  }
}
