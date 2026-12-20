import Game.GameResult;
import Game.Mark;

class Main {
	static final boardX = 80;
	static final boardY = 184;
	static final cellSize = 120;
	static final restartX = 382;
	static final restartY = 40;
	static final restartWidth = 100;
	static final restartHeight = 34;

	static final background = [0.045, 0.065, 0.105];
	static final panel = [0.075, 0.105, 0.16];
	static final cellColor = [0.105, 0.145, 0.21];
	static final textColor = [0.92, 0.95, 0.98];
	static final muted = [0.57, 0.64, 0.73];
	static final xColor = [0.38, 0.82, 0.79];
	static final oColor = [1.0, 0.61, 0.45];
	static final errorColor = [1.0, 0.64, 0.57];

	static var game:Game;
	static var input = "";
	static var message = "";
	static var titleFont:Dynamic;
	static var bodyFont:Dynamic;
	static var smallFont:Dynamic;
	static var markFont:Dynamic;

	static function main():Void {
		Love.load = onLoad;
		Love.draw = onDraw;
		Love.textinput = onTextInput;
		Love.keypressed = onKeyPressed;
		Love.mousepressed = onMousePressed;
	}

	static function onLoad():Void {
		titleFont = LoveGraphics.newFont(29);
		bodyFont = LoveGraphics.newFont(16);
		smallFont = LoveGraphics.newFont(13);
		markFont = LoveGraphics.newFont(70);
		LoveKeyboard.setTextInput(true);
		LoveKeyboard.setKeyRepeat(true);
		restart();
	}

	static function restart():Void {
		game = new Game();
		input = "";
		message = "";
	}

	static function makeMove(position:Int):Void {
		if (game.result != Playing)
			return;
		if (!game.move(position)) {
			message = "That cell is occupied. Try again.";
			return;
		}
		input = "";
		message = "";
		if (game.result == Playing && !game.computerMove(function(max) return LoveMath.random(max) - 1))
			throw "Computer could not make a move";
	}

	static function onTextInput(text:String):Void {
		if (game.result == Playing)
			input += text;
	}

	static function onKeyPressed(key:String):Void {
		if (key == "escape") {
			LoveEvent.quit();
		} else if (key == "f2") {
			restart();
		} else if (game.result == Playing && key == "backspace") {
			var offset = LuaUtf8.offset(input, -1);
			if (offset != null)
				input = LuaString.sub(input, 1, offset - 1);
		} else if (game.result == Playing && (key == "return" || key == "kpenter")) {
			var position = Game.parseMove(input);
			if (position != null)
				makeMove(position);
			else
				message = "Invalid move. Try a coordinate such as a,1.";
		}
	}

	static function onMousePressed(x:Float, y:Float, button:Int):Void {
		if (button != 1)
			return;
		if (x >= restartX && x < restartX + restartWidth && y >= restartY && y < restartY + restartHeight) {
			restart();
		} else if (x >= boardX && x < boardX + cellSize * 3 && y >= boardY && y < boardY + cellSize * 3) {
			var column = Math.floor((x - boardX) / cellSize);
			var row = Math.floor((y - boardY) / cellSize);
			makeMove(row * 3 + column);
		}
	}

	static function drawText(color:Array<Float>, font:Dynamic, value:String, x:Float, y:Float, width:Float, align:String = "left"):Void {
		LoveGraphics.setColor(color[0], color[1], color[2], 1);
		LoveGraphics.setFont(font);
		LoveGraphics.printf(value, x, y, width, align);
	}

	static function onDraw():Void {
		LoveGraphics.clear(background[0], background[1], background[2], 1);
		LoveGraphics.setColor(panel[0], panel[1], panel[2], 1);
		LoveGraphics.rectangle("fill", 24, 24, 472, 702, 16, 16);

		drawText(textColor, titleFont, "Tic-tac-toe", 42, 37, 300);
		drawText(muted, smallFont, "YOU  X     /     COMPUTER  O", 44, 80, 300);
		LoveGraphics.setColor(cellColor[0], cellColor[1], cellColor[2], 1);
		LoveGraphics.rectangle("fill", restartX, restartY, restartWidth, restartHeight, 8, 8);
		drawText(textColor, smallFont, "Restart  F2", restartX, restartY + 9, restartWidth, "center");

		var status = switch game.result {
			case Playing: "Your turn";
			case Won(X): "You win!";
			case Won(O): "Computer wins!";
			case Draw: "It is a draw!";
		};
		drawText(textColor, bodyFont, status, 80, 119, 360, "center");

		for (i in 0...3) {
			drawText(muted, bodyFont, Std.string(i + 1), boardX + i * cellSize, 155, cellSize, "center");
			drawText(muted, bodyFont, String.fromCharCode("a".code + i), 42, boardY + i * cellSize + 49, 26, "center");
		}

		for (i in 0...9) {
			var x = boardX + (i % 3) * cellSize;
			var y = boardY + Std.int(i / 3) * cellSize;
			LoveGraphics.setColor(cellColor[0], cellColor[1], cellColor[2], 1);
			LoveGraphics.rectangle("fill", x + 3, y + 3, cellSize - 6, cellSize - 6, 10, 10);
			switch game.cell(i) {
				case X: drawText(xColor, markFont, "X", x, y + 15, cellSize, "center");
				case O: drawText(oColor, markFont, "O", x, y + 15, cellSize, "center");
				case null:
			}
		}

		drawText(muted, smallFont, "TYPE A COORDINATE AND PRESS ENTER", 80, 566, 360);
		LoveGraphics.setColor(cellColor[0], cellColor[1], cellColor[2], 1);
		LoveGraphics.rectangle("fill", 80, 590, 360, 48, 8, 8);
		LoveGraphics.setScissor(94, 590, 332, 48);
		var cursor = game.result == Playing ? "|" : "";
		drawText(textColor, bodyFont, input + cursor, 96, 604, 328);
		LoveGraphics.setScissor();
		drawText(errorColor, smallFont, message, 80, 651, 360);
		var hint = game.result == Playing ? "Click a cell or type a,1" : "Press F2 to play again";
		drawText(muted, smallFont, hint, 80, 687, 360, "center");
	}
}
