import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_session_provider.dart';
import 'game_screen.dart';

class LobbyScreen extends StatelessWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E), // Custom background
      appBar: AppBar(
        title: const Text('Lobby'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Waiting for opponent...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontFamily: 'PixelFont',
              ), // Assuming pixel font
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              color: Color(0xFFFCD34D),
            ), // Ball yellow
            const SizedBox(height: 40),
            // For now, just a button to jump into game for testing if connected
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final session = context.read<GameSessionProvider>();
                await session.connectAndJoin();

                if (!context.mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => GameScreen(session: session),
                  ),
                );
              },
              child: const Text('Force Start Game (Dev)'),
            ),
          ],
        ),
      ),
    );
  }
}
