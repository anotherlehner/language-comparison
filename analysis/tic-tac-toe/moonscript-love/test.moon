Game = require "game"

eq = (actual, expected) ->
  assert actual == expected, "#{actual} ~= #{expected}"

for text in *{ "a 1", "A 1", "a,1", "A,   1", "1 A", "1,a", " a \t 1 " }
  eq Game.parse_move(text), 1
eq Game.parse_move("c3"), 9
eq Game.parse_move("2b"), 5
for text in *{ "", "a", "1", "d1", "a4", "aa1", "a12", "a,,1", ",a1", "a1,", "a-1" }
  eq Game.parse_move(text), nil
lines = {
  { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }
  { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }
  { 1, 5, 9 }, { 3, 5, 7 }
}
for line in *lines
  game = Game.new!
  others = {}
  for i = 1, 9
    others[#others + 1] = i if i != line[1] and i != line[2] and i != line[3]
  for move in *{ line[1], others[1], line[2], others[2], line[3] }
    assert game\move move
  eq game.result, "X"
  assert not game\move others[3]

game = Game.new!
for move in *{ 1, 4, 2, 5, 9, 6 }
  assert game\move move
eq game.result, "O"

game = Game.new!
for move in *{ 1, 2, 3, 5, 4, 6, 8, 7, 9 }
  assert game\move move
eq game.result, "draw"
assert not game\computer_move math.random

game = Game.new!
assert not game\move(0) and not game\move(10) and not game\move(1.5)
assert not game\computer_move math.random
eq game.turn, "X"
assert game\move 1
assert not game\move 1
eq game.turn, "O"
assert game\computer_move (n) ->
  eq n, 8
  1
eq game.board[1], "X"
eq game.board[2], "O"
eq game.turn, "X"

drawn = {}
_G.love = {
  graphics: {
    newFont: -> {}
    setColor: ->
    setFont: ->
    printf: (value) -> drawn[#drawn + 1] = value
    clear: ->
    rectangle: ->
    setScissor: ->
  }
  keyboard: { setTextInput: ->, setKeyRepeat: -> }
  math: { random: -> 1 }
  event: { quit: -> }
}

require "main"
love.load!
shows = (value) ->
  drawn = {}
  love.draw!
  for item in *drawn
    return true if item == value
  false

love.textinput "invalid"
love.keypressed "return"
assert shows "Invalid move. Try a coordinate such as a,1."
love.keypressed "f2"
love.textinput "A,1x"
love.keypressed "backspace"
love.keypressed "return"
assert shows("X") and shows("O")
love.keypressed "f2"
love.mousepressed 81, 185, 1
love.textinput "a1"
love.keypressed "return"
assert shows "That cell is occupied. Try again."
love.keypressed "f2"
love.textinput "A,   1"
love.keypressed "return"
love.textinput "c3"
love.keypressed "return"
love.mousepressed 81, 305, 1
love.mousepressed 321, 305, 1
assert shows "Computer wins!"
love.keypressed "f2"
assert shows "Your turn"

print "All tests passed."
