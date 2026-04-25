import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/tennis_game.dart';
import '../providers/game_session_provider.dart';
import '../widgets/game_controls.dart';

class GameScreen extends StatefulWidget {
  final GameSessionProvider session;

  const GameScreen({super.key, required this.session});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final TennisGame _game;

  @override
  void initState() {
    super.initState();
    _game = TennisGame(widget.session);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Keep the game centered and maintain 16:9 aspect ratio using FittedBox
          Positioned.fill(
            child: Container(
              color: Colors.black,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: 800,
                    height: 450,
                    child: GameWidget(game: _game),
                  ),
                ),
              ),
            ),
          ),
          // Keep the controls edge-to-edge of the physical screen
          Positioned.fill(
            child: SafeArea(
              child: GameControls(game: _game),
            ),
          ),
        ],
      ),
    );
  }
}
