import 'package:flutter/services.dart';

/// Side-view controls:
/// A (Left), D (Right)
/// Shift (Dash), J (Hit), K (Smash)
class InputSystem {
  bool moveLeft = false; // mapped to A
  bool moveRight = false; // mapped to D
  bool dash = false; // mapped to Shift
  bool hit = false; // mapped to J
  bool smash = false; // mapped to K

  void handleKeyEvent(KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.keyA) {
      moveLeft = isDown;
    } else if (key == LogicalKeyboardKey.keyD) {
      moveRight = isDown;
    } else if (key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight) {
      dash = isDown;
    } else if (key == LogicalKeyboardKey.keyJ) {
      hit = isDown;
    } else if (key == LogicalKeyboardKey.keyK) {
      smash = isDown;
    }
  }

  Map<String, dynamic> getCurrentInput() {
    return {
      'moveLeft': moveLeft,
      'moveRight': moveRight,
      'dash': dash,
      'hit': hit,
      'smash': smash,
    };
  }
}
