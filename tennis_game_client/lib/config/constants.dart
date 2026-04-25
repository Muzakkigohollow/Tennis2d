class GameConstants {
  static const double courtWidth = 800.0;
  static const double worldHeight = 450.0;

  static const double netX = 400.0;
  static const double netWidth = 10.0;
  static const double playerCenterY = 314.0;

  /// Movement bounds for left-edge position.x. Must match server.
  static const double player1MinX = 66.0;
  static const double player1MaxX = 322.0;
  static const double player2MinX = 426.0;
  static const double player2MaxX = 682.0;

  static const double playerWidth = 52.0;
  static const double playerHeight = 92.0;
  static const double playerSize = 60.0; // Fallback for old references

  static const double ballRadius = 10.0;

  static const double moveSpeed = 350.0;
  static const double dashSpeed = 800.0;
  static const double dashDuration = 0.12; // 120ms
  static const double dashRecovery = 0.25; // 250ms
  static const double hitDuration = 0.3; // 300ms
}

enum PlayerState { normal, dashing, recovering }
