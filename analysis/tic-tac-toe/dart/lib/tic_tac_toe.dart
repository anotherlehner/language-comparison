import 'dart:math';

enum Mark { x, o }

enum GameResult { inProgress, xWins, oWins, draw }

/// Parses a row (a-c) and column (1-3), in either order.
int? parseMove(String input) {
  final normalized = input.toLowerCase().replaceAll(RegExp(r'\s'), '');
  if (!RegExp(r'^(?:[abc],?[123]|[123],?[abc])$').hasMatch(normalized)) {
    return null;
  }
  final row = RegExp(r'[abc]').firstMatch(normalized)!.group(0)!.codeUnitAt(0) -
      'a'.codeUnitAt(0);
  final column =
      int.parse(RegExp(r'[123]').firstMatch(normalized)!.group(0)!) - 1;
  return row * 3 + column;
}

class Game {
  static const _winningLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  final List<Mark?> _cells = List.filled(9, null);
  Mark _currentPlayer = Mark.x;
  GameResult _result = GameResult.inProgress;

  List<Mark?> get cells => List.unmodifiable(_cells);
  Mark get currentPlayer => _currentPlayer;
  GameResult get result => _result;

  bool move(int position) {
    if (result != GameResult.inProgress ||
        position < 0 ||
        position >= _cells.length ||
        _cells[position] != null) {
      return false;
    }

    _cells[position] = currentPlayer;
    if (_winningLines.any(
      (line) => line.every((i) => _cells[i] == currentPlayer),
    )) {
      _result = currentPlayer == Mark.x ? GameResult.xWins : GameResult.oWins;
    } else if (_cells.every((cell) => cell != null)) {
      _result = GameResult.draw;
    } else {
      _currentPlayer = currentPlayer == Mark.x ? Mark.o : Mark.x;
    }
    return true;
  }

  bool computerMove(Random random) {
    if (result != GameResult.inProgress || currentPlayer != Mark.o) {
      return false;
    }
    final available = [
      for (var i = 0; i < _cells.length; i++)
        if (_cells[i] == null) i,
    ];
    return move(available[random.nextInt(available.length)]);
  }
}
