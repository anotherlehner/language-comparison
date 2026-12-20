import org.scalajs.dom
import org.scalajs.dom.html
import scala.util.Random

case class Walker(x: Int, y: Int)

val ScreenWidth = 240
val ScreenHeight = 136
val rng = Random()

def getContext(id: String): dom.CanvasRenderingContext2D =
  val canvas = dom.document.getElementById(id).asInstanceOf[html.Canvas]
  canvas.getContext("2d").asInstanceOf[dom.CanvasRenderingContext2D]

def clearCanvas(ctx: dom.CanvasRenderingContext2D, width: Int, height: Int, color: String): Unit =
  ctx.fillStyle = color
  ctx.fillRect(0, 0, width, height)

def drawPixel(ctx: dom.CanvasRenderingContext2D, x: Int, y: Int, color: String): Unit =
  ctx.fillStyle = color
  ctx.fillRect(x, y, 1, 1)

def drawText(ctx: dom.CanvasRenderingContext2D, text: String, x: Int, y: Int, color: String): Unit =
  ctx.fillStyle = color
  ctx.font = "10px monospace"
  ctx.fillText(text, x, y)

def randomOffset(): Int =
  rng.nextInt(3) - 1

def step(walker: Walker): Walker =
  Walker(
    x = walker.x + randomOffset(),
    y = walker.y + randomOffset()
  )

def show(ctx: dom.CanvasRenderingContext2D, walker: Walker): Unit =
  drawPixel(ctx, walker.x, walker.y, "#ff0044")

def gameLoop(ctx: dom.CanvasRenderingContext2D, walker: Walker): Unit =
  val nextWalker = step(walker)
  show(ctx, nextWalker)
  dom.window.requestAnimationFrame(_ => gameLoop(ctx, nextWalker))

@main def run(): Unit =
  val ctx = getContext("tic80-canvas")
  clearCanvas(ctx, ScreenWidth, ScreenHeight, "#1a1c2c")
  drawText(ctx, "Random Walker (Scala.js)", 5, 12, "#f4f4f4")
  val initialWalker = Walker(ScreenWidth / 2, ScreenHeight / 2)
  gameLoop(ctx, initialWalker)