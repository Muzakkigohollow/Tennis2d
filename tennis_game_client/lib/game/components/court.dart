import 'dart:ui';
import 'package:flame/components.dart';
import '../../config/constants.dart';

/// Side-view visible court slab and line work.
class Court extends PositionComponent {
  Court()
    : super(size: Vector2(GameConstants.courtWidth, GameConstants.worldHeight));

  @override
  void render(Canvas canvas) {
    final w = GameConstants.courtWidth;
    final h = GameConstants.worldHeight;
    final courtRect = Rect.fromLTWH(w * 0.08, h * 0.54, w * 0.84, h * 0.30);
    final innerRect = Rect.fromLTWH(
      courtRect.left + 14,
      courtRect.top + 10,
      courtRect.width - 28,
      courtRect.height - 20,
    );

    // Court base with subtle border.
    canvas.drawRect(courtRect, Paint()..color = const Color(0xFF74BA2C));
    canvas.drawRect(
      Rect.fromLTWH(
        courtRect.left - 6,
        courtRect.top - 6,
        courtRect.width + 12,
        courtRect.height + 12,
      ),
      Paint()
        ..color = const Color(0xFF5EA11F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    // White tennis lines
    final linePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawRect(innerRect, linePaint);

    final centerX = innerRect.center.dx;
    canvas.drawLine(
      Offset(centerX, innerRect.top),
      Offset(centerX, innerRect.bottom),
      linePaint,
    );

    final serviceLeft = innerRect.left + innerRect.width * 0.23;
    final serviceRight = innerRect.right - innerRect.width * 0.23;
    final serviceTop = innerRect.top + innerRect.height * 0.22;
    final serviceBottom = innerRect.bottom - innerRect.height * 0.22;

    canvas.drawLine(
      Offset(serviceLeft, serviceTop),
      Offset(serviceRight, serviceTop),
      linePaint,
    );
    canvas.drawLine(
      Offset(serviceLeft, serviceBottom),
      Offset(serviceRight, serviceBottom),
      linePaint,
    );

    final centerServiceLeft = Offset(centerX, serviceTop);
    final centerServiceRight = Offset(centerX, serviceBottom);
    canvas.drawLine(centerServiceLeft, centerServiceRight, linePaint);
  }
}
