local Game = {}
Game.__index = Game

local winning_lines = {
  { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 },
  { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 },
  { 1, 5, 9 }, { 3, 5, 7 },
}

function Game.new()
  return setmetatable({
    board = { "", "", "", "", "", "", "", "", "" },
    turn = "X",
    result = "playing",
  }, Game)
end

function Game.parse_move(input)
  -- Match the Unicode whitespace recognized by the Dart version's \s.
  local text = input:lower():gsub("%s", "")
  local spaces = {
    "\194\160", "\225\154\128", "\226\128[\128-\138]",
    "\226\128\168", "\226\128\169", "\226\128\175",
    "\226\129\159", "\227\128\128", "\239\187\191",
  }
  for _, space in ipairs(spaces) do
    text = text:gsub(space, "")
  end

  local row, column = text:match("^([abc]),?([123])$")
  if not row then
    column, row = text:match("^([123]),?([abc])$")
  end
  if not row then return nil end
  return (row:byte() - ("a"):byte()) * 3 + tonumber(column)
end

function Game:move(position)
  if self.result ~= "playing" or type(position) ~= "number"
    or position % 1 ~= 0 or position < 1 or position > 9
    or self.board[position] ~= "" then
    return false
  end

  self.board[position] = self.turn
  for _, line in ipairs(winning_lines) do
    if self.board[line[1]] == self.turn and self.board[line[2]] == self.turn
      and self.board[line[3]] == self.turn then
      self.result = self.turn
      return true
    end
  end
  for _, cell in ipairs(self.board) do
    if cell == "" then
      self.turn = self.turn == "X" and "O" or "X"
      return true
    end
  end
  self.result = "draw"
  return true
end

function Game:computer_move(random)
  if self.result ~= "playing" or self.turn ~= "O" then return false end
  local available = {}
  for i, cell in ipairs(self.board) do
    if cell == "" then available[#available + 1] = i end
  end
  return self:move(available[random(#available)])
end

return Game
