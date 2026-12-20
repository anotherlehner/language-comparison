import Game.GameResult;
import Game.Mark;

class TestGame {
	static function check(condition:Bool, message:String):Void {
		if (!condition)
			throw message;
	}

	static function play(game:Game, position:Int):Void {
		check(game.move(position), 'Expected a valid move at $position');
	}

	static function testParsing():Void {
		for (input in ["a 1", "A 1", "a,1", "A,   1", "1 A", "1,a", " a \t 1 "])
			check(Game.parseMove(input) == 0, 'Valid input: $input');
		check(Game.parseMove("c3") == 8, "Bottom-right coordinate");
		check(Game.parseMove("2b") == 4, "Reversed coordinate");
		for (input in ["", "a", "1", "d1", "a4", "aa1", "a12", "a,,1", ",a1", "a1,", "a-1"])
			check(Game.parseMove(input) == null, 'Invalid input: $input');
		for (space in [
			"\u00a0", "\u1680", "\u2000", "\u200a", "\u2028",
			"\u2029", "\u202f", "\u205f", "\u3000", "\ufeff"
		])
			check(Game.parseMove("a" + space + "1") == 0, "Unicode whitespace");
		check(Game.parseMove("a\u200b1") == null, "Zero-width space is not whitespace");
	}

	static function testWins():Void {
		var lines = [
			[0, 1, 2], [3, 4, 5], [6, 7, 8],
			[0, 3, 6], [1, 4, 7], [2, 5, 8],
			[0, 4, 8], [2, 4, 6]
		];
		for (line in lines) {
			var game = new Game();
			var others = [for (i in 0...9) if (!line.contains(i)) i];
			for (position in [line[0], others[0], line[1], others[1], line[2]])
				play(game, position);
			check(game.result.match(Won(X)), "Winning line");
			check(!game.move(others[2]), "No moves after a win");
		}
		var game = new Game();
		for (position in [0, 3, 1, 4, 8, 5])
			play(game, position);
		check(game.result.match(Won(O)), "Computer win");
	}

	static function testMoves():Void {
		var game = new Game();
		var first = function(limit:Int):Int {
			check(limit == 8, "Computer should have eight empty cells");
			return 0;
		};
		check(!game.move(-1) && !game.move(9), "Out of bounds");
		check(!game.computerMove(first), "Computer must wait its turn");
		check(game.currentPlayer == X, "Invalid moves preserve the turn");
		play(game, 0);
		check(!game.move(0) && game.currentPlayer == O, "Occupied cell");
		check(game.computerMove(first), "Computer move");
		check(game.cell(0) == X && game.cell(1) == O && game.currentPlayer == X, "Computer selects empty cell");

		var draw = new Game();
		for (position in [0, 1, 2, 4, 3, 5, 7, 6, 8])
			play(draw, position);
		check(draw.result == Draw, "Draw");
		check(!draw.computerMove(first) && !draw.move(0), "No moves after a draw");
	}

	static function main():Void {
		testParsing();
		testWins();
		testMoves();
		Sys.println("All tests passed.");
	}
}
