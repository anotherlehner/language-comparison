pub type CanvasContext

pub type Walker {
  Walker(x: Int, y: Int)
}

@external(javascript, "./walker_ffi.mjs", "getContext")
fn get_context(id: String) -> CanvasContext

@external(javascript, "./walker_ffi.mjs", "clearCanvas")
fn clear_canvas(ctx: CanvasContext, width: Int, height: Int, color: String) -> Nil

@external(javascript, "./walker_ffi.mjs", "drawPixel")
fn draw_pixel(ctx: CanvasContext, x: Int, y: Int, color: String) -> Nil

@external(javascript, "./walker_ffi.mjs", "drawText")
fn draw_text(ctx: CanvasContext, text: String, x: Int, y: Int, color: String) -> Nil

@external(javascript, "./walker_ffi.mjs", "randomOffset")
fn random_offset() -> Int

@external(javascript, "./walker_ffi.mjs", "requestFrame")
fn request_frame(callback: fn() -> Nil) -> Nil

const screen_width = 240
const screen_height = 136

pub fn main() {
  let ctx = get_context("tic80-canvas")

  // BOOT: Clear background (TIC-80 Color 13) & print title
  clear_canvas(ctx, screen_width, screen_height, "#1a1c2c")
  draw_text(ctx, "Random Walker (Gleam)", 5, 12, "#f4f4f4")

  let initial_walker = Walker(x: screen_width / 2, y: screen_height / 2)
  game_loop(ctx, initial_walker)
}

fn step(walker: Walker) -> Walker {
  Walker(
    x: walker.x + random_offset(),
    y: walker.y + random_offset(),
  )
}

fn show(ctx: CanvasContext, walker: Walker) -> Nil {
  // TIC-80 Color 8 (Bright Red)
  draw_pixel(ctx, walker.x, walker.y, "#ff0044")
}

fn game_loop(ctx: CanvasContext, walker: Walker) -> Nil {
  let next_walker = step(walker)
  show(ctx, next_walker)

  request_frame(fn() { game_loop(ctx, next_walker) })
}
