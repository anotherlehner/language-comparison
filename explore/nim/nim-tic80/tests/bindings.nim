import ../src/tic80

proc remapIndex(tile, x, y: int): int {.nimcall.} =
  tile + x + y

proc remapTransform(tile, x, y: int): seq[int] {.nimcall.} =
  @[tile + x + y, 1, 2]

proc exerciseBindings() {.exportc: "exerciseBindings".} =
  doAssert btn(2)
  doAssert btn() == 0x80000000'u32
  doAssert btnp(1, 4, 2)
  doAssert btnp() == 5'u32
  doAssert btnr(1)
  doAssert btnr() == 4'u32
  doAssert key() and key(2) and keyp() and keyp(2, 4, 2)
  doAssert keyr() and keyr(2)
  let m = mouse()
  doAssert m.x == 12 and m.y == 34 and m.left and not m.middle and m.right
  doAssert m.scrollX == -1 and m.scrollY == 2
  cls()
  doAssert pix(1, 2) == 7
  pix(1, 2, 8)
  clip()
  line(1.5, 2, 3, 4, 5)
  rect(1, 2, 3, 4, 5)
  rectb(1, 2, 3, 4, 5)
  rrect(1, 2, 3, 4, 5)
  rrectb(1, 2, 3, 4, 5)
  circ(1, 2, 3, 4)
  circb(1, 2, 3, 4)
  elli(1, 2, 3, 4, 5)
  ellib(1, 2, 3, 4, 5)
  paint(1, 2, 3)
  tri(1, 2, 3, 4, 5, 6, 7)
  trib(1, 2, 3, 4, 5, 6, 7)
  spr(1, 2, 3)
  spr(1, 2, 3, @[0, 2])
  map()
  map(0, 0, 1, 1, 0, 0, -1, 1, remapIndex)
  map(0, 0, 1, 1, 0, 0, @[0, 2], 1, remapIndex)
  map(0, 0, 1, 1, 0, 0, -1, 1, remapTransform)
  map(0, 0, 1, 1, 0, 0, @[0, 2], 1, remapTransform)
  ttri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
  ttri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 1, @[0, 2])
  ttri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 0, 1.0, 2.0, 3.0)
  ttri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12,
    1, @[0, 2], 1.0, 2.0, 3.0)
  textri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, false, 0)
  textri(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, false, @[0, 2])
  doAssert ticPrint("abc", 1, 2) == 18
  doAssert ticPrint("abc", 1, 2, 3, true, 2, true) == 18
  doAssert font("abc", 1, 2, 0) == 18
  music()
  sfx(1)
  sfx(1, 14)
  sfx(1, cstring("C#4"), 30, 2, @[4, 5], 3)
  sfx(1, 14, 30, 2, 5, 3)
  sfx(1, 14, 30, 2, @[4, 5])
  sfxDefault(1, 30, 2)
  sfxDefault(1, 30, 2, 5, 3)
  sfxDefault(1, 30, 2, @[4, 5])
  sfxDefault(1, 30, 2, @[4, 5], 3)
  doAssert fft(1) == 0.5 and ffts(1, 2) == 0.5
  doAssert fftr(1) == 0.5 and fftrs(1) == 0.5
  doAssert vqt(1) == 0.5 and vqts(1) == 0.5 and vqtr(1) == 0.5
  doAssert vqtrs(1) == 0.5 and vqtw(1) == 0.5 and vqtsw(1) == 0.5
  doAssert vqtrw(1) == 0.5 and vqtrsw(1) == 0.5
  doAssert peek(1) == 7 and peek1(1) == 7 and peek2(1) == 7 and peek4(1) == 7
  poke(1, 2)
  poke1(1, 2)
  poke2(1, 2)
  poke4(1, 2)
  memcpy(1, 2, 3)
  memset(1, 2, 3)
  doAssert pmem(1) == -1'i32
  doAssert pmem(1, -1'i32) == -1'i32
  sync()
  doAssert vbank() == 1 and vbank(0) == 1
  doAssert mget(1, 2) == 7 and fget(1, 2)
  mset(1, 2, 3)
  fset(1, 2, true)
  tic80.exit()
  tic80.reset()
  doAssert tic80.time() == 0.5 and tstamp() == 42
  trace("hello")
