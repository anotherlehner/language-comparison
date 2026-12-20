import 'dart:io';
import 'dart:math';

import 'package:tic_tac_toe/tic_tac_toe.dart';

void main() {
  final game = Game();
  final random = Random();
  stdout.writeln('Tic-tac-toe: you are X, computer is O.');

  while (game.result == GameResult.inProgress) {
    _printBoard(game);
    stdout.write('Your move (row a-c, column 1-3): ');
    final input = stdin.readLineSync();
    if (input == null) {
      stdout.writeln('\nInput closed. Goodbye!');
      return;
    }
    final position = parseMove(input);
    if (position == null) {
      stdout.writeln('Invalid move. Try a coordinate such as a,1.');
      continue;
    }
    if (!game.move(position)) {
      stdout.writeln('That cell is occupied. Try again.');
      continue;
    }
    if (game.result == GameResult.inProgress) {
      game.computerMove(random);
    }
  }

  _printBoard(game);
  stdout.writeln(switch (game.result) {
    GameResult.xWins => 'You win!',
    GameResult.oWins => 'Computer wins!',
    GameResult.draw => 'It is a draw!',
    GameResult.inProgress => throw StateError('The game is not finished.'),
  });
}

void _printBoard(Game game) {
  final cells = game.cells;
  stdout.writeln('\n  1 2 3');
  for (var row = 0; row < 3; row++) {
    final values = [
      for (var col = 0; col < 3; col++)
        switch (cells[row * 3 + col]) {
          Mark.x => 'X',
          Mark.o => 'O',
          null => ' ',
        },
    ];
    stdout.writeln('${'abc'[row]} ${values.join('|')}');
    if (row < 2) stdout.writeln('  -+-+-');
  }
}
