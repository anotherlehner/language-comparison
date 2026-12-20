local utf8 = require("utf8")
local Game = require("game")

local game, input, message, fonts
local board_x, board_y, cell_size = 80, 184, 120
local restart_x, restart_y, restart_w, restart_h = 382, 40, 100, 34

local colors = {
  background = { 0.045, 0.065, 0.105 },
  panel = { 0.075, 0.105, 0.16 },
  cell = { 0.105, 0.145, 0.21 },
  text = { 0.92, 0.95, 0.98 },
  muted = { 0.57, 0.64, 0.73 },
  x = { 0.38, 0.82, 0.79 },
  o = { 1, 0.61, 0.45 },
  error = { 1, 0.64, 0.57 },
}

local function restart()
  game = Game.new()
  input = ""
  message = ""
end

function love.load()
  fonts = {
    title = love.graphics.newFont(29),
    body = love.graphics.newFont(16),
    small = love.graphics.newFont(13),
    mark = love.graphics.newFont(70),
  }
  love.keyboard.setTextInput(true)
  love.keyboard.setKeyRepeat(true)
  restart()
end

local function make_move(position)
  if game.result ~= "playing" then return end
  if not game:move(position) then
    message = "That cell is occupied. Try again."
    return
  end
  input = ""
  message = ""
  if game.result == "playing" then
    assert(game:computer_move(love.math.random), "Computer could not make a move")
  end
end

function love.textinput(text)
  if game.result == "playing" then input = input .. text end
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  elseif key == "f2" then
    restart()
  elseif game.result == "playing" and key == "backspace" then
    local offset = utf8.offset(input, -1)
    if offset then input = input:sub(1, offset - 1) end
  elseif game.result == "playing" and (key == "return" or key == "kpenter") then
    local position = Game.parse_move(input)
    if position then
      make_move(position)
    else
      message = "Invalid move. Try a coordinate such as a,1."
    end
  end
end

function love.mousepressed(x, y, button)
  if button ~= 1 then return end
  if x >= restart_x and x < restart_x + restart_w
    and y >= restart_y and y < restart_y + restart_h then
    restart()
  elseif x >= board_x and x < board_x + cell_size * 3
    and y >= board_y and y < board_y + cell_size * 3 then
    local column = math.floor((x - board_x) / cell_size)
    local row = math.floor((y - board_y) / cell_size)
    make_move(row * 3 + column + 1)
  end
end

local function text(color, font, value, x, y, width, align)
  love.graphics.setColor(color)
  love.graphics.setFont(font)
  love.graphics.printf(value, x, y, width, align or "left")
end

function love.draw()
  local g = love.graphics
  g.clear(colors.background)
  g.setColor(colors.panel)
  g.rectangle("fill", 24, 24, 472, 702, 16, 16)

  text(colors.text, fonts.title, "Tic-tac-toe", 42, 37, 300)
  text(colors.muted, fonts.small, "YOU  X     /     COMPUTER  O", 44, 80, 300)
  g.setColor(colors.cell)
  g.rectangle("fill", restart_x, restart_y, restart_w, restart_h, 8, 8)
  text(colors.text, fonts.small, "Restart  F2", restart_x, restart_y + 9, restart_w, "center")

  local status = ({
    playing = "Your turn",
    X = "You win!",
    O = "Computer wins!",
    draw = "It is a draw!",
  })[game.result]
  text(colors.text, fonts.body, status, 80, 119, 360, "center")

  for i = 0, 2 do
    text(colors.muted, fonts.body, tostring(i + 1),
      board_x + i * cell_size, 155, cell_size, "center")
    text(colors.muted, fonts.body, string.char(("a"):byte() + i),
      42, board_y + i * cell_size + 49, 26, "center")
  end

  for i, mark in ipairs(game.board) do
    local x = board_x + ((i - 1) % 3) * cell_size
    local y = board_y + math.floor((i - 1) / 3) * cell_size
    g.setColor(colors.cell)
    g.rectangle("fill", x + 3, y + 3, cell_size - 6, cell_size - 6, 10, 10)
    if mark ~= "" then
      text(colors[mark:lower()], fonts.mark, mark, x, y + 15, cell_size, "center")
    end
  end

  text(colors.muted, fonts.small, "TYPE A COORDINATE AND PRESS ENTER", 80, 566, 360)
  g.setColor(colors.cell)
  g.rectangle("fill", 80, 590, 360, 48, 8, 8)
  g.setScissor(94, 590, 332, 48)
  local cursor = game.result == "playing" and "|" or ""
  text(colors.text, fonts.body, input .. cursor, 96, 604, 328)
  g.setScissor()
  text(colors.error, fonts.small, message, 80, 651, 360)
  local hint = game.result == "playing" and "Click a cell or type a,1" or "Press F2 to play again"
  text(colors.muted, fonts.small, hint, 80, 687, 360, "center")
end
