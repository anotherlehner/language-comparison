import std/[options, random, unittest]
import game

suite "coordinate parsing":
  test "accepts either order, case, whitespace, and an optional comma":
    for input in ["a 1", "A 1", "a,1", "A,   1", "1 A", "1,a", " a \t 1 "]:
      check parseMove(input) == some(0)
    check parseMove("c3") == some(8)
    check parseMove("2b") == some(4)

  test "rejects malformed or ambiguous coordinates":
    for input in ["", "a", "1", "d1", "a4", "aa1", "a12", "a,,1",
                  ",a1", "a1,", "a-1", "\xFF"]:
      check parseMove(input).isNone
    check parseMove("a\xC2\xA01").isNone

suite "game rules":
  test "detects each winning line and prevents moves after a win":
    let lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6]
    ]
    for line in lines:
      var game = newGame()
      var others: seq[int]
      for position in 0..8:
        if position notin line:
          others.add(position)
      for position in [line[0], others[0], line[1], others[1], line[2]]:
        check game.move(position)
      check game.gameResult == XWins
      check not game.move(others[2])

  test "detects an O win and a draw":
    var won = newGame()
    for position in [0, 3, 1, 4, 8, 5]:
      check won.move(position)
    check won.gameResult == OWins

    var drawn = newGame()
    for position in [0, 1, 2, 4, 3, 5, 7, 6, 8]:
      check drawn.move(position)
    check drawn.gameResult == Draw
    var rng = initRand(1)
    check not drawn.computerMove(rng)

  test "invalid moves do not change the turn or board":
    var game = newGame()
    var rng = initRand(1)
    check not game.move(-1)
    check not game.move(9)
    check not game.computerMove(rng)
    check game.currentPlayer == X
    check game.move(0)
    check not game.move(0)
    check game.currentPlayer == O
    check game.cell(0) == X

  test "computer picks an empty cell":
    for seed in 0..30:
      var game = newGame()
      var rng = initRand(seed)
      check game.move(0)
      check game.computerMove(rng)
      check game.cell(0) == X
      var computerMarks = 0
      for i in 0..8:
        if game.cell(i) == O:
          inc computerMarks
      check computerMarks == 1
      check game.currentPlayer == X
