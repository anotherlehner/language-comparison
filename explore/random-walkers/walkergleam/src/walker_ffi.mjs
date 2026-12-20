export function getContext(id) {
  let ctx = document.getElementById(id).getContext("2d");
	ctx.imageSmoothingEnabled=false;
	ctx.scale(4, 4);
	return ctx;
}

export function clearCanvas(ctx, width, height, color) {
  ctx.fillStyle = color;
  ctx.fillRect(0, 0, width, height);
}

export function drawPixel(ctx, x, y, color) {
  ctx.fillStyle = color;
  ctx.fillRect(x, y, 1, 1);
}

export function drawText(ctx, text, x, y, color) {
  ctx.fillStyle = color;
  ctx.font = "8px monospace";
  ctx.fillText(text, x, y);
}

export function randomOffset() {
  return Math.floor(Math.random() * 3) - 1; // -1, 0, or 1
}

export function requestFrame(callback) {
  window.requestAnimationFrame(callback);
}
