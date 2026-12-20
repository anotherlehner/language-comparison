local drawn = {}
local love = {
  graphics = {
    newFont = function() return {} end,
    setColor = function() end,
    setFont = function() end,
    printf = function(text) drawn[#drawn + 1] = text end,
    clear = function() end,
    rectangle = function() end,
    setScissor = function() end
  },
  keyboard = { setTextInput = function() end, setKeyRepeat = function() end },
  math = { random = function() return 1 end },
  event = { quit = function() end }
}
_G.love = love

dofile("build/main.lua")
love.load()

local function shows(text)
  drawn = {}
  love.draw()
  for _, value in ipairs(drawn) do
    if value == text then
      return true
    end
  end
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
assert(shows("X") and shows("O"))
love.keypressed("escape")
print("LÖVE callback smoke test passed.")
