local canvas_width = 240
local canvas_height = 136

local g = love.graphics

local canvas = nil
local walker = {
    x = canvas_width / 2,
    y = canvas_height / 2
}

local function random(min, max)
    local fmin = math.ceil(min)
    local fmax = math.floor(max)
    return fmin + math.floor(math.random() * ((fmax - fmin) + 1))
end

local function step(state)
    return {
        x = state.x + random(-1, 1),
        y = state.y + random(-1, 1)
    }
end

local function render_walker(canvas, state)
    g.setCanvas(canvas)
    g.setColor(1, 0.3, 0.4, 1)
    g.points(state.x, state.y)
    g.setCanvas()
end

function love.load()
    math.randomseed(os.time())
    g.setDefaultFilter("nearest", "nearest")
    canvas = g.newCanvas(canvas_width, canvas_height)
    g.setCanvas(canvas)
    g.clear(0.1, 0.1, 0.25, 1)
    g.setColor(1, 1, 1, 1)
    g.print("Random Walker (Fennel)", 5, 5)
    g.setCanvas()
end

function love.update(dt)
    walker = step(walker)
    render_walker(canvas, walker)
end

function love.draw()
    local w, h = g.getDimensions()
    local scale_x = w / canvas_width
    local scale_y = h / canvas_height
    
    g.setColor(1, 1, 1, 1)
    g.draw(canvas, 0, 0, 0, scale_x, scale_y)
end