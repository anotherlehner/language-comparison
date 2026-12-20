import tic80
import std/random
import std/strformat

var
  t = 0
  x = 96
  y = 24

randomize()

proc tic() {.exportc: "TIC".} =
  if btn(0): dec y
  if btn(1): inc y
  if btn(2): dec x
  if btn(3): inc x

  cls(13)
  spr(1 + (t mod 60 div 30) * 2, x, y, 14, 3, 0, 0, 2, 2)
  let num = rand(100)
  ticPrint("HELLO WORLD!", 84, 84)
  ticPrint("Rand: {$num}".fmt, 84, 94)
  inc t
