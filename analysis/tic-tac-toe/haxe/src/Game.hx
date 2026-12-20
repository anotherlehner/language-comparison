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
	public static inline final BOARD_SIDE = 3;
	public static inline final CELL_COUNT = BOARD_SIDE * BOARD_SIDE;
	static inline final COORDINATE_LENGTH = 2;
	static inline final SEPARATOR_POSITION = COORDINATE_LENGTH >> 1;
	static final LAST_ROW_LABEL = String.fromCharCode("a".charCodeAt(0) + BOARD_SIDE - 1);
	static final LAST_COLUMN_LABEL = String.fromCharCode("1".charCodeAt(0) + BOARD_SIDE - 1);

	static final winningLines = buildWinningLines();

	static function boardIndex(row:Int, column:Int):Int {
		return row * BOARD_SIDE + column;
	}

	static function buildWinningLines():Array<Array<Int>> {
		var lines = [];
		for (row in 0...BOARD_SIDE)
			lines.push([for (column in 0...BOARD_SIDE) boardIndex(row, column)]);
		for (column in 0...BOARD_SIDE)
			lines.push([for (row in 0...BOARD_SIDE) boardIndex(row, column)]);
		lines.push([for (index in 0...BOARD_SIDE) boardIndex(index, index)]);
		lines.push([for (index in 0...BOARD_SIDE) boardIndex(index, BOARD_SIDE - 1 - index)]);
		return lines;
	}

	final board:Array<Null<Mark>>;
	public var currentPlayer(default, null):Mark = X;
	public var result(default, null):GameResult = Playing;

	public function new() {
		board = [for (_ in 0...CELL_COUNT) null];
	}

	public function cell(position:Int):Null<Mark> {
		return board[position];
	}

	public static function parseMove(input:String):Null<Int> {
		var text = ~/[\t-\r ]/g.replace(input.toLowerCase(), "");

		if (text.length == COORDINATE_LENGTH + 1 && text.charAt(SEPARATOR_POSITION) == ",")
			text = text.charAt(0) + text.charAt(COORDINATE_LENGTH);
		if (text.length != COORDINATE_LENGTH)
			return null;

		var row = text.charAt(0);
		var column = text.charAt(1);
		if (row >= "1" && row <= LAST_COLUMN_LABEL && column >= "a" && column <= LAST_ROW_LABEL) {
			var tmp = row;
			row = column;
			column = tmp;
		}
		if (row < "a" || row > LAST_ROW_LABEL || column < "1" || column > LAST_COLUMN_LABEL)
			return null;
		return (row.charCodeAt(0) - "a".charCodeAt(0)) * BOARD_SIDE
			+ column.charCodeAt(0) - "1".charCodeAt(0);
	}

	public function move(position:Int):Bool {
		if (result != Playing || position < 0 || position >= CELL_COUNT || board[position] != null)
			return false;

		board[position] = currentPlayer;
		for (line in winningLines) {
			var isWinningLine = true;
			for (position in line) {
				if (board[position] != currentPlayer) {
					isWinningLine = false;
					break;
				}
			}
			if (isWinningLine) {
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
		var available = [for (i in 0...CELL_COUNT) if (board[i] == null) i];
		return move(available[random(available.length)]);
	}
}
