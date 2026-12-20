"use strict";
function _Overflow_tag() {}
_Overflow_tag.prototype.__isMLExn = true;
_Overflow_tag.prototype.name = "Overflow";
const _Overflow = new _Overflow_tag();
const MIN_INT54 = -0x20000000000000;
const MAX_INT54 = 0x1fffffffffffff;
function _Int54_add(x, y) {
    const z = x + y;
    if ((MIN_INT54 < z && z <= MAX_INT54) || (z === MIN_INT54 && (x & 1) === (y & 1))) {
        return z;
    } else {
        throw _Overflow;
    }
}
function _function(f) {
    return function() {
        return f(arguments);
    };
}
{
 const window = globalThis.window;
 let gameLoop;
 gameLoop = function(ctx, x, y) {
  const tmp = window.randomOffset();
  const tmp1 = _Int54_add(x, tmp);
  const tmp2 = window.randomOffset();
  const tmp3 = _Int54_add(y, tmp2);
  window.drawPixel(ctx, tmp1, tmp3, "#ff0044");
  window.requestFrame(_function(function(args) {
   gameLoop(ctx, tmp1, tmp3);
   return undefined;
  }));
  return undefined;
 };
 {
  const tmp = window.getContext("tic80-canvas");
  window.clearCanvas(tmp, 240, 136, "#1a1c2c");
  window.drawText(tmp, "Random Walker (SML)", 5, 12, "#f4f4f4");
  gameLoop(tmp, 120, 68);
 }
}
