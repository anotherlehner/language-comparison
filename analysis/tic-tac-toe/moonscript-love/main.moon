Game = require "game"

game, input, message, fonts = nil, "", "", nil
ASCII_PRINTABLE_MIN = 32
ASCII_PRINTABLE_MAX = 126
PRIMARY_MOUSE_BUTTON = 1

layout = {
  panel: { x: 24, y: 24, width: 472, height: 702, radius: 16 }
  title: { x: 42, y: 37, width: 300 }
  player_hint: { x: 44, y: 80, width: 300 }
  restart: { x: 382, y: 40, width: 100, height: 34, radius: 8, text_y: 9 }
  status: { x: 80, y: 119, width: 360 }
  board: { x: 80, y: 184, cell_size: 120, label_y: 155, row_label_x: 42, row_label_y_offset: 49, row_label_width: 26 }
  cell: { inset: 3, radius: 10 }
  mark_y_offset: 15
  coordinate_hint: { x: 80, y: 566, width: 360 }
  input: { x: 80, y: 590, width: 360, height: 48, radius: 8 }
  input_text: { x: 96, y: 604, width: 328, clip_x: 94, clip_y: 590, clip_width: 332, clip_height: 48 }
  message: { x: 80, y: 651, width: 360 }
  footer: { x: 80, y: 687, width: 360 }
}

font_sizes = { title: 29, body: 16, small: 13, mark: 70 }

colors = {
  background: { 0.045, 0.065, 0.105 }
  panel: { 0.075, 0.105, 0.16 }
  cell: { 0.105, 0.145, 0.21 }
  text: { 0.92, 0.95, 0.98 }
  muted: { 0.57, 0.64, 0.73 }
  x: { 0.38, 0.82, 0.79 }
  o: { 1, 0.61, 0.45 }
  error: { 1, 0.64, 0.57 }
}

restart = ->
  game = Game.new!
  input = ""
  message = ""

love.load = ->
  fonts = {
    title: love.graphics.newFont font_sizes.title
    body: love.graphics.newFont font_sizes.body
    small: love.graphics.newFont font_sizes.small
    mark: love.graphics.newFont font_sizes.mark
  }
  love.keyboard.setTextInput true
  love.keyboard.setKeyRepeat true
  restart!

make_move = (position) ->
  return if game.result != "playing"
  unless game\move position
    message = "That cell is occupied. Try again."
    return
  input = ""
  message = ""
  if game.result == "playing"
    assert game\computer_move(love.math.random), "Computer could not make a move"

love.textinput = (text) ->
  return unless game.result == "playing"
  for index = 1, #text
    character = text\sub index, index
    code = string.byte character
    input ..= character if code >= ASCII_PRINTABLE_MIN and code <= ASCII_PRINTABLE_MAX

love.keypressed = (key) ->
  if key == "escape"
    love.event.quit!
  elseif key == "f2"
    restart!
  elseif game.result == "playing" and key == "backspace"
    input = input\sub(1, #input - 1) if #input > 0
  elseif game.result == "playing" and (key == "return" or key == "kpenter")
    position = Game.parse_move input
    if position
      make_move position
    else
      message = "Invalid move. Try a coordinate such as a,1."

love.mousepressed = (x, y, button) ->
  return unless button == PRIMARY_MOUSE_BUTTON
  restart_button = layout.restart
  if x >= restart_button.x and x < restart_button.x + restart_button.width and
      y >= restart_button.y and y < restart_button.y + restart_button.height
    restart!
  else
    board = layout.board
    board_width = board.cell_size * Game.BOARD_WIDTH
    board_height = board.cell_size * Game.BOARD_HEIGHT
    if x >= board.x and x < board.x + board_width and
        y >= board.y and y < board.y + board_height
      column = math.floor (x - board.x) / board.cell_size
      row = math.floor (y - board.y) / board.cell_size
      make_move row * Game.BOARD_WIDTH + column + 1

text = (color, font, value, x, y, width, align = "left") ->
  love.graphics.setColor color
  love.graphics.setFont font
  love.graphics.printf value, x, y, width, align

love.draw = ->
  g = love.graphics
  g.clear colors.background
  g.setColor colors.panel
  panel = layout.panel
  g.rectangle "fill", panel.x, panel.y, panel.width, panel.height, panel.radius, panel.radius

  title = layout.title
  text colors.text, fonts.title, "Tic-tac-toe", title.x, title.y, title.width
  player_hint = layout.player_hint
  text colors.muted, fonts.small, "YOU  X     /     COMPUTER  O", player_hint.x, player_hint.y, player_hint.width
  g.setColor colors.cell
  restart_button = layout.restart
  g.rectangle "fill", restart_button.x, restart_button.y, restart_button.width, restart_button.height, restart_button.radius, restart_button.radius
  text colors.text, fonts.small, "Restart  F2", restart_button.x, restart_button.y + restart_button.text_y, restart_button.width, "center"

  statuses = {
    playing: "Your turn"
    X: "You win!"
    O: "Computer wins!"
    draw: "It is a draw!"
  }
  status = layout.status
  text colors.text, fonts.body, statuses[game.result], status.x, status.y, status.width, "center"

  board = layout.board
  row_labels = Game.ROW_LABELS
  for i = 1, Game.BOARD_WIDTH
    text colors.muted, fonts.body, tostring(i),
      board.x + (i - 1) * board.cell_size, board.label_y, board.cell_size, "center"
    text colors.muted, fonts.body, row_labels\sub(i, i),
      board.row_label_x, board.y + (i - 1) * board.cell_size + board.row_label_y_offset,
      board.row_label_width, "center"

  for i = 1, #game.board
    mark = game.board[i]
    x = board.x + ((i - 1) % Game.BOARD_WIDTH) * board.cell_size
    y = board.y + math.floor((i - 1) / Game.BOARD_WIDTH) * board.cell_size
    cell = layout.cell
    g.setColor colors.cell
    g.rectangle "fill", x + cell.inset, y + cell.inset,
      board.cell_size - cell.inset * 2, board.cell_size - cell.inset * 2,
      cell.radius, cell.radius
    if mark != ""
      text colors[string.lower mark], fonts.mark, mark, x, y + layout.mark_y_offset, board.cell_size, "center"

  coordinate_hint = layout.coordinate_hint
  text colors.muted, fonts.small, "TYPE A COORDINATE AND PRESS ENTER",
    coordinate_hint.x, coordinate_hint.y, coordinate_hint.width
  g.setColor colors.cell
  input_box = layout.input
  g.rectangle "fill", input_box.x, input_box.y, input_box.width, input_box.height,
    input_box.radius, input_box.radius
  input_text = layout.input_text
  g.setScissor input_text.clip_x, input_text.clip_y, input_text.clip_width, input_text.clip_height
  cursor = if game.result == "playing" then "|" else ""
  text colors.text, fonts.body, input .. cursor, input_text.x, input_text.y, input_text.width
  g.setScissor!
  message_layout = layout.message
  text colors.error, fonts.small, message,
    message_layout.x, message_layout.y, message_layout.width
  hint = if game.result == "playing" then "Click a cell or type a,1" else "Press F2 to play again"
  footer = layout.footer
  text colors.muted, fonts.small, hint, footer.x, footer.y, footer.width, "center"
