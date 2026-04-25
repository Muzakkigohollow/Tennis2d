import 'package:flame/components.dart';
import '../sprites/sprite_loader.dart';
import '../../config/constants.dart';
import '../../models/server_snapshot.dart';

/// Side-view court player (horizontal movement only).
class PlayerComponent extends PositionComponent {
  PlayerComponent({required this.isPlayer1});

  final bool isPlayer1;

  @override
  Future<void> onLoad() async {
    size = Vector2(GameConstants.playerWidth, GameConstants.playerHeight);
    final spawnX = isPlayer1
        ? GameConstants.courtWidth * 0.25
        : GameConstants.courtWidth * 0.75;
    final spawnY = GameConstants.playerCenterY;
    setPosition(spawnX, spawnY);
    add(PlayerSprite(isPlayer1: isPlayer1));
  }

  void setPosition(double x, double y) {
    position.x = x - width / 2;
    position.y = y - height / 2;
    _clampPosition();
  }

  /// Apply full authoritative player state from server snapshot.
  /// Call during reconciliation before replaying inputs to avoid state machine glitches
  /// (dash, hit, smash).
  void applySnapshot(PlayerSnapshot snap) {
    setPosition(snap.x, snap.y);
    vx = snap.vx;
    vy = snap.vy;
    state = PlayerState.values[snap.state];
    stateTimer = snap.stateTimer;
    dashDirectionX = snap.dashDirectionX;
    dashDirectionY = snap.dashDirectionY;
    isHitting = snap.isHitting;
    isSmashing = snap.isSmashing;
    hitTimer = snap.hitTimer;
  }

  /// Clamp position to server-side bounds.
  void _clampPosition() {
    if (isPlayer1) {
      position.x = position.x.clamp(
        GameConstants.player1MinX,
        GameConstants.player1MaxX,
      );
    } else {
      position.x = position.x.clamp(
        GameConstants.player2MinX,
        GameConstants.player2MaxX,
      );
    }
    // Keep players grounded in side-view layout.
    position.y = GameConstants.playerCenterY - height / 2;
  }

  double vx = 0.0;
  double vy = 0.0;
  PlayerState state = PlayerState.normal;
  double stateTimer = 0;
  double dashDirectionX = 0;
  double dashDirectionY = 0;

  bool isHitting = false;
  bool isSmashing = false;
  double hitTimer = 0;

  void applyInput(Map<String, dynamic> input, double dt) {
    // 1. Dash trigger
    if (state == PlayerState.normal &&
        input['dash'] == true &&
        (input['moveLeft'] == true || input['moveRight'] == true)) {
      state = PlayerState.dashing;
      stateTimer = GameConstants.dashDuration;
      dashDirectionX = input['moveLeft'] == true ? -1 : (input['moveRight'] == true ? 1 : 0);
      dashDirectionY = 0;
    }

    // 2. Hit/Smash trigger
    if (state == PlayerState.normal && !isHitting && !isSmashing) {
      if (input['hit'] == true) {
        isHitting = true;
        hitTimer = GameConstants.hitDuration;
      } else if (input['smash'] == true) {
        isSmashing = true;
        hitTimer = GameConstants.hitDuration;
      }
    }

    // 3. Horizontal movement only for side-view gameplay.
    if (state == PlayerState.dashing) {
      position.x += dashDirectionX * GameConstants.dashSpeed * dt;
    } else {
      double dx = 0;
      if (input['moveLeft'] == true) dx -= 1;
      if (input['moveRight'] == true) dx += 1;

      position.x += dx * GameConstants.moveSpeed * dt;
    }

    _clampPosition();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (state == PlayerState.dashing) {
      stateTimer -= dt;
      if (stateTimer <= 0) {
        state = PlayerState.recovering;
        stateTimer = GameConstants.dashRecovery;
      }
    } else if (state == PlayerState.recovering) {
      stateTimer -= dt;
      if (stateTimer <= 0) {
        state = PlayerState.normal;
      }
    }

    if (isHitting || isSmashing) {
      hitTimer -= dt;
      if (hitTimer <= 0) {
        isHitting = false;
        isSmashing = false;
      }
    }
  }
}

class PlayerSprite extends SpriteComponent {
  PlayerSprite({required this.isPlayer1}) : super(sprite: SpriteLoader.player1);

  final bool isPlayer1;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = isPlayer1 ? SpriteLoader.player1 : SpriteLoader.player2;
    size = Vector2(GameConstants.playerWidth, GameConstants.playerHeight);
  }
}
