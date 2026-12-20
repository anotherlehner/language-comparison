local Game = require("game")

local function eq(actual, expected)
  assert(actual == expected, tostring(actual) .. " ~= " .. tostring(expected))
end

for _, text in ipairs({ "a 1", "A 1", "a,1", "A,   1", "1 A", "1,a", " a \t 1 " }) do
  eq(Game.parse_move(text), 1)
end
eq(Game.parse_move("c3"), 9)
eq(Game.parse_move("2b"), 5)
for _, text in ipairs({ "", "a", "1", "d1", "a4", "aa1", "a12", "a,,1", ",a1", "a1,", "a-1" }) do
  eq(Game.parse_move(text), nil)
end
for _, space in ipairs({
  "\194\160", "\225\154\128", "\226\128\128", "\226\128\138",
  "\226\128\168", "\226\128\169", "\226\128\175",
  "\226\129\159", "\227\128\128", "\239\187\191",
}) do
  eq(Game.parse_move("A" .. space .. "1"), 1)
end
eq(Game.parse_move("a\226\128\139" .. "1"), nil)

local lines = {
  { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 },
  { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 },
  { 1, 5, 9 }, { 3, 5, 7 },
}
for _, line in ipairs(lines) do
  local game = Game.new()
  local others = {}
  for i = 1, 9 do
    if i ~= line[1] and i ~= line[2] and i ~= line[3] then
      others[#others + 1] = i
    end
  end
  for _, move in ipairs({ line[1], others[1], line[2], others[2], line[3] }) do
    assert(game:move(move))
  end
  eq(game.result, "X")
  assert(not game:move(others[3]))
end

local game = Game.new()
for _, move in ipairs({ 1, 4, 2, 5, 9, 6 }) do assert(game:move(move)) end
eq(game.result, "O")

game = Game.new()
for _, move in ipairs({ 1, 2, 3, 5, 4, 6, 8, 7, 9 }) do assert(game:move(move)) end
eq(game.result, "draw")
assert(not game:computer_move(math.random))

game = Game.new()
assert(not game:move(0) and not game:move(10) and not game:move(1.5))
assert(not game:computer_move(math.random))
eq(game.turn, "X")
assert(game:move(1))
assert(not game:move(1))
eq(game.turn, "O")
assert(game:computer_move(function(n) eq(n, 8); return 1 end))
eq(game.board[1], "X")
eq(game.board[2], "O")
eq(game.turn, "X")

-- Exercise the LÖVE callbacks without opening a window.
local drawn = {}
love = {
  graphics = {
    newFont = function() return {} end,
    setColor = function() end,
    setFont = function() end,
    printf = function(value) drawn[#drawn + 1] = value end,
    clear = function() end,
    rectangle = function() end,
    setScissor = function() end,
  },
  keyboard = { setTextInput = function() end, setKeyRepeat = function() end },
  math = { random = function() return 1 end },
  event = { quit = function() end },
}
require("main")
love.load()
local function shows(value)
  drawn = {}
  love.draw()
  for _, item in ipairs(drawn) do if item == value then return true end end
  return false
end
love.textinput("invalid")
love.keypressed("return")
assert(shows("Invalid move. Try a coordinate such as a,1."))
love.keypressed("f2")
love.textinput("A,1\194\160x")
love.keypressed("backspace")
love.keypressed("backspace")
love.keypressed("return")
assert(shows("X") and shows("O"))
love.keypressed("f2")
love.mousepressed(81, 185, 1)
love.textinput("a1")
love.keypressed("return")
assert(shows("That cell is occupied. Try again."))
love.keypressed("f2")
love.textinput("A,   1")
love.keypressed("return")
love.textinput("c3")
love.keypressed("return")
love.mousepressed(81, 305, 1)
love.mousepressed(321, 305, 1)
assert(shows("Computer wins!"))
love.keypressed("f2")
assert(shows("Your turn"))
print("All tests passed.")
