export function getContext(id) {
  const canvas = document.getElementById(id);
  return canvas.getContext("2d");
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
  ctx.font = "10px monospace";
  ctx.fillText(text, x, y);
}

export function randomOffset() {
  return Math.floor(Math.random() * 3) - 1; // Returns -1, 0, or 1
}

export function requestFrame(callback) {
  requestAnimationFrame(() => callback());
}