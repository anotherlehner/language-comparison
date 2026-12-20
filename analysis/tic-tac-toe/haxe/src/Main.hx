import Game.GameResult;
import Game.Mark;
import haxe.io.Eof;

class Main {
	static function printBoard(game:Game):Void {
		Sys.println("\n  1 2 3");
		for (row in 0...Game.BOARD_SIDE) {
			var cells = [];
			for (column in 0...Game.BOARD_SIDE) {
				cells.push(switch game.cell(row * Game.BOARD_SIDE + column) {
					case X: "X";
					case O: "O";
					case null: " ";
				});
			}
			Sys.println(String.fromCharCode("a".charCodeAt(0) + row) + " " + cells.join("|"));
			if (row < Game.BOARD_SIDE - 1)
				Sys.println("  -+-+-");
		}
	}

	static function main():Void {
		var game = new Game();
		Sys.println("Tic-tac-toe: you are X, computer is O.");

		while (game.result == Playing) {
			printBoard(game);
			Sys.print("Your move (row a-c, column 1-3): ");
			Sys.stdout().flush();

			var input:String;
			try {
				input = Sys.stdin().readLine();
			} catch (_:Eof) {
				Sys.println("\nInput closed. Goodbye!");
				return;
			}
			var position = Game.parseMove(input);
			if (position == null)
				Sys.println("Invalid move. Try a coordinate such as a,1.");
			else if (!game.move(position))
				Sys.println("That cell is occupied. Try again.");
			else if (game.result == Playing && !game.computerMove(Std.random))
				throw "Computer could not make a move";
		}

		printBoard(game);
		switch game.result {
			case Won(X): Sys.println("You win!");
			case Won(O): Sys.println("Computer wins!");
			case Draw: Sys.println("It is a draw!");
			case Playing: throw "The game is not finished";
		}
	}
}
