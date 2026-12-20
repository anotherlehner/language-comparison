enum Mark {
	X;
	O;
}

enum GameResult {
	Playing;
	Won(mark:Mark);
	Draw;
}

class Game {
	static final winningLines = [
		[0, 1, 2], [3, 4, 5], [6, 7, 8],
		[0, 3, 6], [1, 4, 7], [2, 5, 8],
		[0, 4, 8], [2, 4, 6]
	];

	static final unicodeSpaces = [
		"\u00a0", "\u1680", "\u2000", "\u2001", "\u2002", "\u2003",
		"\u2004", "\u2005", "\u2006", "\u2007", "\u2008", "\u2009",
		"\u200a", "\u2028", "\u2029", "\u202f", "\u205f", "\u3000", "\ufeff"
	];

	final board:Array<Null<Mark>>;
	public var currentPlayer(default, null):Mark = X;
	public var result(default, null):GameResult = Playing;

	public function new() {
		board = [for (_ in 0...9) null];
	}

	public function cell(position:Int):Null<Mark> {
		return board[position];
	}

	public static function parseMove(input:String):Null<Int> {
		var text = input.toLowerCase();
		for (code in 9...14)
			text = StringTools.replace(text, String.fromCharCode(code), "");
		text = StringTools.replace(text, " ", "");
		for (space in unicodeSpaces)
			text = StringTools.replace(text, space, "");

		if (text.length == 3 && text.charAt(1) == ",")
			text = text.charAt(0) + text.charAt(2);
		if (text.length != 2)
			return null;

		var row = text.charCodeAt(0);
		var column = text.charCodeAt(1);
		if (row >= 49 && row <= 51 && column >= 97 && column <= 99) {
			var tmp = row;
			row = column;
			column = tmp;
		}
		if (row < 97 || row > 99 || column < 49 || column > 51)
			return null;
		return (row - 97) * 3 + column - 49;
	}

	public function move(position:Int):Bool {
		if (result != Playing || position < 0 || position >= board.length || board[position] != null)
			return false;

		board[position] = currentPlayer;
		for (line in winningLines) {
			if (board[line[0]] == currentPlayer && board[line[1]] == currentPlayer
				&& board[line[2]] == currentPlayer) {
				result = Won(currentPlayer);
				return true;
			}
		}
		for (mark in board) {
			if (mark == null) {
				currentPlayer = currentPlayer == X ? O : X;
				return true;
			}
		}
		result = Draw;
		return true;
	}

	public function computerMove(random:Int->Int):Bool {
		if (result != Playing || currentPlayer != O)
			return false;
		var available = [for (i in 0...board.length) if (board[i] == null) i];
		return move(available[random(available.length)]);
	}
}
