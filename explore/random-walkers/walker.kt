import kotlinx.browser.document
import kotlinx.browser.window
import org.w3c.dom.CanvasRenderingContext2D
import org.w3c.dom.HTMLCanvasElement
import kotlin.random.Random

data class Walker(val x: Int, val y: Int)

const val SCREEN_WIDTH = 240
const val SCREEN_HEIGHT = 136

fun getContext(id: String): CanvasRenderingContext2D =
    (document.getElementById(id) as HTMLCanvasElement).getContext("2d") as CanvasRenderingContext2D

fun CanvasRenderingContext2D.clear(width: Int, height: Int, color: String) {
    fillStyle = color
    fillRect(0.0, 0.0, width.toDouble(), height.toDouble())
}

fun CanvasRenderingContext2D.drawPixel(x: Int, y: Int, color: String) {
    fillStyle = color
    fillRect(x.toDouble(), y.toDouble(), 1.0, 1.0)
}

fun CanvasRenderingContext2D.drawText(text: String, x: Int, y: Int, color: String) {
    fillStyle = color
    font = "10px monospace"
    fillText(text, x.toDouble(), y.toDouble())
}

fun randomOffset(): Int = Random.nextInt(-1, 2)

fun Walker.step(): Walker = Walker(
    x = x + randomOffset(),
    y = y + randomOffset()
)

fun CanvasRenderingContext2D.show(walker: Walker) =
    drawPixel(walker.x, walker.y, "#ff0044")

fun gameLoop(ctx: CanvasRenderingContext2D, walker: Walker) {
    val nextWalker = walker.step()
    ctx.show(nextWalker)
    window.requestAnimationFrame { gameLoop(ctx, nextWalker) }
}

fun main() {
    val ctx = getContext("tic80-canvas")

    // BOOT: Clear background (TIC-80 Color 13) & print title
    ctx.clear(SCREEN_WIDTH, SCREEN_HEIGHT, "#1a1c2c")
    ctx.drawText("Random Walker (Kotlin/JS)", 5, 12, "#f4f4f4")

    val initialWalker = Walker(x = SCREEN_WIDTH / 2, y = SCREEN_HEIGHT / 2)
    gameLoop(ctx, initialWalker)
}