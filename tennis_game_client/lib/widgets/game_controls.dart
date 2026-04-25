import 'package:flutter/material.dart';
import '../game/tennis_game.dart';

class GameControls extends StatelessWidget {
  final TennisGame game;

  const GameControls({super.key, required this.game});

  Widget _buildButton({
    required Widget child,
    required void Function(bool) onChanged,
    required double size,
    Color? color,
    String? keyHint,
  }) {
    return Listener(
      onPointerDown: (_) => onChanged(true),
      onPointerUp: (_) => onChanged(false),
      onPointerCancel: (_) => onChanged(false),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            margin: const EdgeInsets.all(4),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: (color ?? Colors.white).withOpacity(0.4),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.8),
                width: 2,
              ),
            ),
            child: Center(
              child: child,
            ),
          ),
          if (keyHint != null)
            Positioned(
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white54, width: 1),
                ),
                child: Text(
                  keyHint,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double shortSide = screenSize.width < screenSize.height ? screenSize.width : screenSize.height;
    
    // Scale button size based on screen, capped between 40 and 80.
    final double buttonSize = (shortSide * 0.18).clamp(45.0, 75.0);
    final double dpadSize = buttonSize * 2.8;
    final double dpadOffset = (dpadSize - buttonSize) / 2;
    final double padding = shortSide * 0.05;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Stack(
        children: [
          // Movement
          Align(
            alignment: Alignment.bottomLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildButton(
                  child: Icon(Icons.keyboard_arrow_left, color: Colors.white, size: buttonSize * 0.6),
                  size: buttonSize,
                  keyHint: 'A',
                  onChanged: (v) => game.inputSystem.moveLeft = v,
                ),
                SizedBox(width: buttonSize * 0.5),
                _buildButton(
                  child: Icon(Icons.keyboard_arrow_right, color: Colors.white, size: buttonSize * 0.6),
                  size: buttonSize,
                  keyHint: 'D',
                  onChanged: (v) => game.inputSystem.moveRight = v,
                ),
              ],
            ),
          ),
          
          // Action Buttons
          Align(
            alignment: Alignment.bottomRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildButton(
                  child: Text('DASH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: buttonSize * 0.2)),
                  size: buttonSize,
                  color: Colors.blueAccent,
                  keyHint: 'Shift',
                  onChanged: (v) => game.inputSystem.dash = v,
                ),
                SizedBox(width: buttonSize * 0.15),
                _buildButton(
                  child: Text('HIT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: buttonSize * 0.25)),
                  size: buttonSize,
                  color: Colors.green,
                  keyHint: 'J',
                  onChanged: (v) => game.inputSystem.hit = v,
                ),
                SizedBox(width: buttonSize * 0.15),
                _buildButton(
                  child: Text('SMASH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: buttonSize * 0.2)),
                  size: buttonSize,
                  color: Colors.redAccent,
                  keyHint: 'K',
                  onChanged: (v) => game.inputSystem.smash = v,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
