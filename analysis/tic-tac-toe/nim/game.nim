import std/[options, random, strutils]

const
  BoardSide* = 3
  BoardCellCount* = BoardSide * BoardSide
  CoordinateLength = 2
  SeparatorPosition = CoordinateLength div 2
  LastRowLabel = chr(ord('a') + BoardSide - 1)
  LastColumnLabel = chr(ord('1') + BoardSide - 1)

type
  Mark* = enum Empty, X, O
  GameResult* = enum Playing, XWins, OWins, Draw
  Game* = object
    board: array[BoardCellCount, Mark]
    turn: Mark
    state: GameResult

proc buildWinningLines(): seq[array[BoardSide, int]] =
  for row in 0..<BoardSide:
    var line: array[BoardSide, int]
    for column in 0..<BoardSide:
      line[column] = row * BoardSide + column
    result.add(line)

  for column in 0..<BoardSide:
    var line: array[BoardSide, int]
    for row in 0..<BoardSide:
      line[row] = row * BoardSide + column
    result.add(line)

  var descendingDiagonal: array[BoardSide, int]
  var ascendingDiagonal: array[BoardSide, int]
  for index in 0..<BoardSide:
    descendingDiagonal[index] = index * BoardSide + index
    ascendingDiagonal[index] = index * BoardSide + BoardSide - 1 - index
  result.add(descendingDiagonal)
  result.add(ascendingDiagonal)

let winningLines = buildWinningLines()

proc newGame*(): Game =
  Game(turn: X, state: Playing)

proc cell*(game: Game, position: range[0..BoardCellCount - 1]): Mark =
  game.board[position]

proc currentPlayer*(game: Game): Mark = game.turn
proc gameResult*(game: Game): GameResult = game.state

proc isAsciiWhitespace(character: char): bool =
  character in {'\t'..'\r', ' '}

proc parseMove*(input: string): Option[int] =
  var text = ""
  for character in input:
    if not isAsciiWhitespace(character):
      text.add(character.toLowerAscii)

  if text.len == CoordinateLength + 1 and text[SeparatorPosition] == ',':
    text = $text[0] & $text[CoordinateLength]
  if text.len != CoordinateLength:
    return none(int)

  var row = text[0]
  var column = text[1]
  if row in '1'..LastColumnLabel and column in 'a'..LastRowLabel:
    swap(row, column)
  if row notin 'a'..LastRowLabel or column notin '1'..LastColumnLabel:
    return none(int)
  some((ord(row) - ord('a')) * BoardSide + ord(column) - ord('1'))

proc move*(game: var Game, position: int): bool =
  if game.state != Playing or position notin 0..<BoardCellCount or game.board[position] != Empty:
    return false

  game.board[position] = game.turn
  for line in winningLines:
    var isWinningLine = true
    for position in line:
      if game.board[position] != game.turn:
        isWinningLine = false
        break
    if isWinningLine:
      game.state = if game.turn == X: XWins else: OWins
      return true

  for mark in game.board:
    if mark == Empty:
      game.turn = if game.turn == X: O else: X
      return true
  game.state = Draw
  true

proc computerMove*(game: var Game, rng: var Rand): bool =
  if game.state != Playing or game.turn != O:
    return false

  var available: seq[int]
  for position, mark in game.board:
    if mark == Empty:
      available.add(position)
  game.move(available[rng.rand(available.high)])
