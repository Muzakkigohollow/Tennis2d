import 'package:flutter/material.dart';
import 'lobby_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'PIXEL TENNIS',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFCD34D),
                letterSpacing: 4,
                // fontFamily: 'PixelFont', // TODO: Add font asset
              ),
            ),
            const SizedBox(height: 60),
            _buildPixelButton(context, 'FIND MATCH', () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LobbyScreen()),
              );
            }),
            const SizedBox(height: 20),
            _buildPixelButton(context, 'CREATE ROOM', () {
              // TODO: Create room logic
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LobbyScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPixelButton(
    BuildContext context,
    String text,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: 200,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2D5A27), // Court green
          foregroundColor: Colors.white,
          shape: const BeveledRectangleBorder(), // Pixel-ish corners
          elevation: 8,
          shadowColor: Colors.black,
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
