import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

/// Lightweight gameplay HUD inspired by the reference layout:
/// - left/right side labels
/// - centered score ribbon
/// - opponent connection status
class HudComponent extends PositionComponent {
  HudComponent()
      : super(
          position: Vector2.zero(),
          size: Vector2(GameConstants.courtWidth, GameConstants.worldHeight),
          priority: 100,
        );

  late final RectangleComponent _scoreBg;
  late final RectangleComponent _leftCardBg;
  late final RectangleComponent _rightCardBg;
  late final TextComponent _scoreText;
  late final TextComponent _leftLabel;
  late final TextComponent _rightLabel;
  late final TextComponent _statusText;
  late final TextComponent _actionText;
  bool _isReady = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _leftCardBg = RectangleComponent(
      position: Vector2(8, 8),
      size: Vector2(136, 44),
      paint: Paint()..color = const Color(0xB72B3A67),
    );
    add(_leftCardBg);

    _rightCardBg = RectangleComponent(
      position: Vector2(size.x - 144, 8),
      size: Vector2(136, 44),
      paint: Paint()..color = const Color(0xB76B2E67),
    );
    add(_rightCardBg);

    _scoreBg = RectangleComponent(
      position: Vector2(size.x * 0.41, size.y * 0.86),
      size: Vector2(size.x * 0.18, 50),
      paint: Paint()..color = const Color(0xCC5F3DC4),
    );
    add(_scoreBg);

    _scoreText = TextComponent(
      position: Vector2(size.x * 0.5, size.y * 0.89),
      anchor: Anchor.center,
      text: '0 : 0',
      textRenderer: TextPaint(
        style: TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 24.0,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(_scoreText);

    _leftLabel = TextComponent(
      position: Vector2(16, 18),
      text: 'P1  Player 1',
      textRenderer: TextPaint(
        style: TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 15.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    add(_leftLabel);

    _rightLabel = TextComponent(
      position: Vector2(size.x - 16, 18),
      anchor: Anchor.topRight,
      text: 'P2  Player 2',
      textRenderer: TextPaint(
        style: TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 15.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    add(_rightLabel);

    _statusText = TextComponent(
      position: Vector2(size.x * 0.5, 60),
      anchor: Anchor.topCenter,
      text: 'Waiting for opponent...',
      textRenderer: TextPaint(
        style: TextStyle(
          color: Color(0xFFFDE68A),
          fontSize: 15.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    add(_statusText);

    _actionText = TextComponent(
      position: Vector2(size.x * 0.5, 86),
      anchor: Anchor.topCenter,
      text: '',
      textRenderer: TextPaint(
        style: TextStyle(
          color: const Color(0xFFEAF2FF),
          fontSize: 18.0,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    add(_actionText);

    _isReady = true;
  }

  void updateHud({
    required int p1Score,
    required int p2Score,
    required bool hasOpponent,
    required String actionText,
  }) {
    if (!_isReady) return;
    _scoreText.text = '$p1Score : $p2Score';
    _statusText.text = hasOpponent ? '' : 'Waiting for opponent...';
    _actionText.text = actionText;
  }
}
