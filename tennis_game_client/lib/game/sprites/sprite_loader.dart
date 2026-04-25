import 'package:flame/components.dart';

class SpriteLoader {
  static late Sprite ball;
  static late Sprite player1;
  static late Sprite
  player2; // We might tint player1 for player2 or use a separate sprite
  static late Sprite courtTile;
  static late Sprite netSegment;

  static Future<void> loadAll() async {
    // Flame Sprite.load() prepends "assets/images/"; pubspec has assets/images/sprites/
    const prefix = 'sprites/';
    ball = await _loadSprite('${prefix}ball.png');
    player1 = await _loadSprite('${prefix}player.png');
    player2 = player1;
    courtTile = await _loadSprite('${prefix}court_tile.png');
    netSegment = await _loadSprite('${prefix}net_segment.png');
  }

  static Future<Sprite> _loadSprite(String path) async {
    return await Sprite.load(path);
  }
}
