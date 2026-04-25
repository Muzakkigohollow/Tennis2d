import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

/// Side-view net centered on the visible court.
class Net extends PositionComponent {
  Net()
    : super(
        position: Vector2(
          GameConstants.netX - GameConstants.netWidth / 2,
          GameConstants.worldHeight * 0.52,
        ),
        size: Vector2(
          GameConstants.netWidth,
          GameConstants.worldHeight * 0.32,
        ),
      );

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Net: white strip with dark center detail.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = const Color(0xFFF5F5F5),
    );

    canvas.drawRect(
      Rect.fromLTWH(width / 2 - 1, 0, 2, height),
      Paint()..color = const Color(0xFF2D2D2D),
    );
  }
}
