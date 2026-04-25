import 'dart:ui';
import 'package:flame/components.dart';
import '../../config/constants.dart';

/// Side-view stadium backdrop tuned to the reference screenshot.
class BackgroundComponent extends PositionComponent {
  BackgroundComponent()
      : super(
          size: Vector2(GameConstants.courtWidth, GameConstants.worldHeight),
        );

  @override
  void render(Canvas canvas) {
    final skyHeight = height * 0.52;

    // Sky gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, skyHeight),
      Paint()
        ..shader = Gradient.linear(
          const Offset(0, 0),
          Offset(0, skyHeight),
          const [Color(0xFF66D2F2), Color(0xFF3FA3E5)],
        ),
    );

    // Distant city silhouettes
    final cityPaint = Paint()..color = const Color(0xFF2F7FC2);
    const barW = 46.0;
    final cityTop = skyHeight * 0.45;
    for (double x = 0; x < width; x += barW + 16) {
      final buildingH = 20 + ((x ~/ 62) % 4) * 14;
      canvas.drawRect(
        Rect.fromLTWH(x, cityTop - buildingH.toDouble(), barW, buildingH.toDouble()),
        cityPaint,
      );
    }

    // Stands
    canvas.drawRect(
      Rect.fromLTWH(0, skyHeight, width, height * 0.24),
      Paint()..color = const Color(0xFF233B5A),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, skyHeight + height * 0.17, width, height * 0.07),
      Paint()..color = const Color(0xFF1C2E47),
    );

    // Crowd dots
    final crowdPaint = Paint()..color = const Color(0xFFBFC8D8);
    const crowdSpacingX = 20.0;
    const crowdSpacingY = 16.0;
    final crowdStartY = skyHeight + 12;
    final crowdEndY = skyHeight + height * 0.13;
    for (double y = crowdStartY; y <= crowdEndY; y += crowdSpacingY) {
      for (double x = 10; x < width - 10; x += crowdSpacingX) {
        canvas.drawCircle(Offset(x, y), 2.2, crowdPaint);
      }
    }

    // Ground behind court
    canvas.drawRect(
      Rect.fromLTWH(0, skyHeight + height * 0.24, width, height),
      Paint()..color = const Color(0xFF4A9A2F),
    );

    // Dirt strip in the foreground (bottom edge in reference).
    canvas.drawRect(
      Rect.fromLTWH(0, height * 0.87, width, height * 0.13),
      Paint()..color = const Color(0xFF9B673F),
    );
  }
}
