import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../config/constants.dart';
import '../models/server_snapshot.dart';
import '../providers/game_session_provider.dart';
import '../utils/input_buffer.dart';
import 'components/background_component.dart';
import 'components/ball.dart';
import 'components/court.dart';
import 'components/hud_component.dart';
import 'components/net.dart';
import 'components/player_component.dart';
import 'sprites/sprite_loader.dart';
import 'systems/input_system.dart';
import 'systems/prediction_system.dart';

/// 2D side-on tennis. X = left/right, Y = vertical (jump/ball). No depth.
class TennisGame extends FlameGame
    with HasKeyboardHandlerComponents, HasCollisionDetection {
  TennisGame(this._session);

  final GameSessionProvider _session;

  late PlayerComponent player1;
  late PlayerComponent player2;
  late Ball ball;
  late HudComponent hud;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await SpriteLoader.loadAll();

    add(BackgroundComponent());
    add(Court());
    add(Net());

    player1 = PlayerComponent(isPlayer1: true);
    player2 = PlayerComponent(isPlayer1: false);
    ball = Ball();
    hud = HudComponent();

    add(player1);
    add(player2);
    add(ball);
    add(hud);

    // Side-on view: fixed 800x450 world, scales to screen
    camera.viewport = FixedResolutionViewport(
      resolution: Vector2(GameConstants.courtWidth, GameConstants.worldHeight),
    );
    camera.viewfinder.anchor = Anchor.topLeft;
  }

  final InputSystem inputSystem = InputSystem();
  final InputBuffer inputBuffer = InputBuffer();
  int _sequenceNumber = 0;
  int _lastReconciledInput = 0;

  final PredictionSystem _predictionSystem = PredictionSystem();

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final result = super.onKeyEvent(event, keysPressed);
    inputSystem.handleKeyEvent(event);
    return result;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 1. Reconcile local player with latest authoritative state (if needed)
    _reconcileIfNeeded();

    // 2. Read current input and buffer it
    final inputState = inputSystem.getCurrentInput();
    _sequenceNumber++;
    inputBuffer.add(_sequenceNumber, inputState, dt);

    // 3. Send current input state to the authoritative server.
    _session.sendPlayerInput({
      'sequenceNumber': _sequenceNumber,
      ...inputState,
    });

    // 4. Apply local prediction for the player we control.
    _predictionSystem.applyInputToPlayer(player1, inputState, dt);

    // 5. Apply latest authoritative snapshot to remote entities (ball/opponent).
    final snapshot = _session.latestSnapshot;
    if (snapshot != null) {
      _applySnapshotRemote(snapshot);
    }
  }

  void _applySnapshotRemote(ServerSnapshot snapshot) {
    // Ball position is always driven by the authoritative snapshot.
    ball.updatePosition(snapshot.ball.x, snapshot.ball.y, snapshot.ball.vy);

    final myPlayerId = _session.myPlayerId;
    PlayerSnapshot? opponent;
    int p1Score = 0;
    int p2Score = 0;
    String actionText = '';

    for (final p in snapshot.players) {
      if (p.isPlayer1) {
        p1Score = p.score;
      } else {
        p2Score = p.score;
      }
      if (p.isSmashing) {
        actionText = '${p.isPlayer1 ? 'P1' : 'P2'} - smash';
      } else if (p.isHitting && actionText.isEmpty) {
        actionText = '${p.isPlayer1 ? 'P1' : 'P2'} - hit';
      }
      if (myPlayerId != null && p.id == myPlayerId) continue; // Local player
      if (p.id.startsWith('dummy-')) continue; // Ignore dummy players

      opponent = p;
    }

    // Only update opponent when a valid (non-dummy) snapshot exists.
    // If no real opponent yet, keep current opponent state to avoid flicker.
    if (opponent != null) {
      player2.applySnapshot(opponent);
    }

    hud.updateHud(
      p1Score: p1Score,
      p2Score: p2Score,
      hasOpponent: opponent != null,
      actionText: actionText,
    );
  }

  void _reconcileIfNeeded() {
    final snapshot = _session.latestSnapshot;
    if (snapshot == null) return;

    final myId = _session.myPlayerId;
    if (myId == null) return;

    PlayerSnapshot? mySnap;
    for (final p in snapshot.players) {
      if (p.id == myId) {
        mySnap = p;
        break;
      }
    }
    if (mySnap == null) return;

    final lastProcessed = mySnap.lastProcessedInput;
    if (lastProcessed <= _lastReconciledInput) return;
    _lastReconciledInput = lastProcessed;

    // Apply full authoritative state (position, velocity, state machine) before replay.
    player1.applySnapshot(mySnap);

    // Drop confirmed inputs and replay remaining inputs using same movement logic.
    inputBuffer.discardUpTo(lastProcessed);
    _predictionSystem.replayInputs(player1, inputBuffer.pendingInputs);
  }
}
