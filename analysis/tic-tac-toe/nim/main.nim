import std/[options, random]
import game

proc printBoard(game: Game) =
  echo "\n  1 2 3"
  for row in 0..<BoardSide:
    stdout.write(char(ord('a') + row), " ")
    for column in 0..<BoardSide:
      let symbol = case game.cell(row * BoardSide + column)
        of Empty: ' '
        of X: 'X'
        of O: 'O'
      stdout.write(symbol)
      if column < BoardSide - 1:
        stdout.write('|')
    echo ""
    if row < BoardSide - 1:
      echo "  -+-+-"

proc main() =
  var game = newGame()
  var rng = initRand()
  echo "Tic-tac-toe: you are X, computer is O."

  while game.gameResult == Playing:
    printBoard(game)
    stdout.write("Your move (row a-c, column 1-3): ")
    stdout.flushFile()
    var input: string
    if not stdin.readLine(input):
      echo "\nInput closed. Goodbye!"
      return

    let position = parseMove(input)
    if position.isNone:
      echo "Invalid move. Try a coordinate such as a,1."
    elif not game.move(position.get):
      echo "That cell is occupied. Try again."
    elif game.gameResult == Playing:
      if not game.computerMove(rng):
        raise newException(Defect, "Computer could not make a move")

  printBoard(game)
  case game.gameResult
  of XWins: echo "You win!"
  of OWins: echo "Computer wins!"
  of Draw: echo "It is a draw!"
  of Playing: raise newException(Defect, "The game is not finished")

when isMainModule:
  main()
