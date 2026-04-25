import 'package:flutter/foundation.dart';

class GameProvider with ChangeNotifier {
  int _player1Score = 0;
  int _player2Score = 0;

  int get player1Score => _player1Score;
  int get player2Score => _player2Score;

  void updateScore(int p1, int p2) {
    _player1Score = p1;
    _player2Score = p2;
    notifyListeners();
  }
}
