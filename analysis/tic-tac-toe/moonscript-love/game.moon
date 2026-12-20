Game = {}
Game.__index = Game

BOARD_WIDTH = 3
BOARD_HEIGHT = 3
ROW_LABELS = "abc"
COLUMN_LABELS = "123"
Game.BOARD_WIDTH = BOARD_WIDTH
Game.BOARD_HEIGHT = BOARD_HEIGHT
Game.ROW_LABELS = ROW_LABELS

cell_position = (row, column) ->
  (row - 1) * BOARD_WIDTH + column

winning_lines = {}
for row = 1, BOARD_HEIGHT
  line = {}
  for column = 1, BOARD_WIDTH
    line[#line + 1] = cell_position row, column
  winning_lines[#winning_lines + 1] = line

for column = 1, BOARD_WIDTH
  line = {}
  for row = 1, BOARD_HEIGHT
    line[#line + 1] = cell_position row, column
  winning_lines[#winning_lines + 1] = line

diagonal = {}
reverse_diagonal = {}
for index = 1, BOARD_WIDTH
  diagonal[#diagonal + 1] = cell_position index, index
  reverse_diagonal[#reverse_diagonal + 1] = cell_position index, BOARD_WIDTH - index + 1
winning_lines[#winning_lines + 1] = diagonal
winning_lines[#winning_lines + 1] = reverse_diagonal

Game.new = ->
  board = {}
  for index = 1, BOARD_WIDTH * BOARD_HEIGHT
    board[index] = ""
  setmetatable {
    board: board
    turn: "X"
    result: "playing"
  }, Game

Game.parse_move = (input) ->
  text = input\lower!\gsub "%s", ""

  row, column = text\match "^([" .. ROW_LABELS .. "]),?([" .. COLUMN_LABELS .. "])$"
  unless row
    column, row = text\match "^([" .. COLUMN_LABELS .. "]),?([" .. ROW_LABELS .. "])$"
  return nil unless row
  cell_position ROW_LABELS\find(row), COLUMN_LABELS\find(column)

Game.move = (self, position) ->
  if self.result != "playing" or type(position) != "number" or
      position % 1 != 0 or position < 1 or position > #self.board or
      self.board[position] != ""
    return false

  self.board[position] = self.turn
  for line in *winning_lines
    winning_line = true
    for cell in *line
      unless self.board[cell] == self.turn
        winning_line = false
        break
    if winning_line
      self.result = self.turn
      return true

  for cell in *self.board
    if cell == ""
      self.turn = if self.turn == "X" then "O" else "X"
      return true
  self.result = "draw"
  true

Game.computer_move = (self, random) ->
  return false unless self.result == "playing" and self.turn == "O"

  available = {}
  for i = 1, #self.board
    cell = self.board[i]
    available[#available + 1] = i if cell == ""
  self\move available[random #available]

Game
