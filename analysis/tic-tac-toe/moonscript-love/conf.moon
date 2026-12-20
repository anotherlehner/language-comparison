WINDOW_WIDTH = 520
WINDOW_HEIGHT = 750

love.conf = (t) ->
  t.window.title = "Tic-tac-toe"
  t.window.width = WINDOW_WIDTH
  t.window.height = WINDOW_HEIGHT
  t.window.resizable = false
  t.modules.audio = false
  t.modules.physics = false
