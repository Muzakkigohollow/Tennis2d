import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'dart:ui';
import '../sprites/sprite_loader.dart';
import '../../config/constants.dart';

/// Pure 2D top-down view.
class Ball extends PositionComponent {
  Ball() : super(size: Vector2.all(GameConstants.ballRadius * 2));

  double _lastVy = 0;

  @override
  Future<void> onLoad() async {
    position = Vector2(
      GameConstants.courtWidth / 2 - width / 2,
      GameConstants.worldHeight / 2 - height / 2,
    );
    add(
      CircleComponent(
        radius: GameConstants.ballRadius * 0.7,
        position: Vector2(GameConstants.ballRadius * 0.3, GameConstants.ballRadius * 0.9),
        paint: Paint()..color = const Color(0x55000000),
      ),
    );
    add(SpriteComponent(sprite: SpriteLoader.ball, size: size));
  }

  void updatePosition(double x, double y, [double vy = 0]) {
    // If the ball bounced off the top or bottom wall (vy flipped)
    if (_lastVy != 0 && vy != 0 && _lastVy.sign != vy.sign) {
      if (y < GameConstants.ballRadius * 4 || y > GameConstants.worldHeight - GameConstants.ballRadius * 4) {
        FlameAudio.play('bounce.wav');
      }
    }
    _lastVy = vy;

    position.setValues(x - width / 2, y - height / 2);
  }
}
