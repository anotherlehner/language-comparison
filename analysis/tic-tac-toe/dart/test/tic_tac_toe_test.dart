import 'dart:io';
import 'dart:math';

import 'package:test/test.dart';
import 'package:tic_tac_toe/tic_tac_toe.dart';

void main() {
  group('parseMove', () {
    test(
      'accepts either coordinate order, case, whitespace and optional comma',
      () {
        for (final input in [
          'a 1',
          'A 1',
          'a,1',
          'A,   1',
          '1 A',
          '1,a',
          ' a \t 1 ',
        ]) {
          expect(parseMove(input), 0, reason: input);
        }
        expect(parseMove('c3'), 8);
        expect(parseMove('2b'), 4);
      },
    );

    test('rejects invalid and ambiguous coordinates', () {
      for (final input in [
        '',
        'a',
        '1',
        'd1',
        'a4',
        'aa1',
        'a12',
        'a,,1',
        ',a1',
        'a1,',
        'a-1',
      ]) {
        expect(parseMove(input), isNull, reason: input);
      }
    });
  });

  group('Game', () {
    test('detects every winning line', () {
      const winningLines = [
        [0, 1, 2],
        [3, 4, 5],
        [6, 7, 8],
        [0, 3, 6],
        [1, 4, 7],
        [2, 5, 8],
        [0, 4, 8],
        [2, 4, 6],
      ];
      for (final line in winningLines) {
        final game = Game();
        final others = [
          for (var i = 0; i < 9; i++)
            if (!line.contains(i)) i,
        ];
        for (var i = 0; i < 3; i++) {
          expect(game.move(line[i]), isTrue);
          if (i < 2) expect(game.move(others[i]), isTrue);
        }
        expect(game.result, GameResult.xWins, reason: '$line');
        expect(game.move(others[2]), isFalse);
      }
    });

    test('detects a computer win and a draw', () {
      final win = Game();
      for (final move in [0, 3, 1, 4, 8, 5]) {
        expect(win.move(move), isTrue);
      }
      expect(win.result, GameResult.oWins);

      final draw = Game();
      for (final move in [0, 1, 2, 4, 3, 5, 7, 6, 8]) {
        expect(draw.move(move), isTrue);
      }
      expect(draw.result, GameResult.draw);
      expect(draw.computerMove(Random(0)), isFalse);
    });

    test('rejects invalid moves without changing turns or the board', () {
      final game = Game();
      expect(game.move(-1), isFalse);
      expect(game.move(9), isFalse);
      expect(game.computerMove(Random(0)), isFalse);
      expect(game.currentPlayer, Mark.x);
      expect(game.move(0), isTrue);
      expect(game.move(0), isFalse);
      expect(game.currentPlayer, Mark.o);
      expect(game.cells[0], Mark.x);
      expect(() => game.cells[1] = Mark.o, throwsUnsupportedError);
    });

    test('computer chooses an empty cell on its turn', () {
      final game = Game();
      game.move(0);
      expect(game.computerMove(Random(0)), isTrue);
      expect(game.cells.where((cell) => cell == Mark.o), hasLength(1));
      expect(game.cells[0], Mark.x);
      expect(game.currentPlayer, Mark.x);
    });
  });

  test(
    'terminal handles invalid input, occupied cells and end of input',
    () async {
      final process = await Process.start(Platform.resolvedExecutable, [
        'run',
        'bin/tic_tac_toe.dart',
      ]);
      process.stdin.write('invalid\na1\na1\n');
      await process.stdin.close();
      final output =
          await process.stdout.transform(systemEncoding.decoder).join();
      final errors =
          await process.stderr.transform(systemEncoding.decoder).join();
      expect(await process.exitCode, 0, reason: errors);
      expect(output, contains('  1 2 3'));
      expect(output, contains('Invalid move.'));
      expect(output, contains('That cell is occupied.'));
      expect(output, contains('Input closed. Goodbye!'));
    },
  );
}
