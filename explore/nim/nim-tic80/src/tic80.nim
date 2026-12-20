## TIC-80 JavaScript cartridge bindings. Compile with `nim js`, not `nim c`.
## Copy this file into a Nim project and `import tic80`. TIC-80 supplies the
## global functions at runtime; newer APIs require a compatible TIC-80 version.
## Define callbacks such as `proc tic() {.exportc: "TIC".}` in your cartridge.

when not defined(js):
  {.error: "tic80 bindings require Nim's JavaScript backend".}

type
  MapRemap* = proc(tile, x, y: int): int {.nimcall.}
  MapRemapTransform* = proc(tile, x, y: int): seq[int] {.nimcall.}
  MouseState* = object
    x*, y*: int
    left*, middle*, right*: bool
    scrollX*, scrollY*: int

# Input

## Test one gamepad button (0..31), or return the 32-bit mask of held buttons.
proc btn*(index: int): bool {.importc, nodecl.}
proc btn*(): uint32 {.importc, nodecl.}
## Test a newly pressed button, optionally repeating after hold/period frames;
## without an index return the mask of newly pressed buttons.
proc btnp*(index: int, hold = -1, period = -1): bool {.importc, nodecl.}
proc btnp*(): uint32 {.importc, nodecl.}
## Test a released button, or return the mask of released buttons (TIC-80 1.4+).
proc btnr*(index: int): bool {.importc, nodecl.}
proc btnr*(): uint32 {.importc, nodecl.}
## Test a key code, or any key when omitted.
proc key*(code: int): bool {.importc, nodecl.}
proc key*(): bool {.importc, nodecl.}
## Test a newly pressed key; hold/period enable repeating. Omit for any key.
proc keyp*(code: int, hold = -1, period = -1): bool {.importc, nodecl.}
proc keyp*(): bool {.importc, nodecl.}
## Test a released key, or any released key (TIC-80 1.4+).
proc keyr*(code: int): bool {.importc, nodecl.}
proc keyr*(): bool {.importc, nodecl.}

type RawMouse = distinct int
proc rawMouse(): RawMouse {.importc: "mouse", nodecl.}
proc mouseInt(m: RawMouse, index: int): int {.importjs: "#[#]".}
proc mouseBool(m: RawMouse, index: int): bool {.importjs: "#[#]".}
proc mouse*(): MouseState =
  ## Read mouse position, three buttons, and horizontal/vertical scroll.
  let m = rawMouse()
  MouseState(x: mouseInt(m, 0), y: mouseInt(m, 1),
    left: mouseBool(m, 2), middle: mouseBool(m, 3), right: mouseBool(m, 4),
    scrollX: mouseInt(m, 5), scrollY: mouseInt(m, 6))

# Drawing

## Clear the screen to a palette color (default 0).
proc cls*(color = 0) {.importc, nodecl.}
## Read a pixel's palette index, or set it to color.
proc pix*(x, y: int): int {.importc, nodecl.}
proc pix*(x, y, color: int) {.importc, nodecl.}
## Restrict drawing to a rectangle; omit arguments to reset to the screen.
proc clip*(x = 0, y = 0, width = 240, height = 136) {.importc, nodecl.}
## Draw a line between two screen coordinates.
proc line*(x0, y0, x1, y1: float, color: int) {.importc, nodecl.}
## Draw a filled rectangle.
proc rect*(x, y, width, height, color: int) {.importc, nodecl.}
## Draw a rectangle outline.
proc rectb*(x, y, width, height, color: int) {.importc, nodecl.}
## Draw a filled rounded rectangle; -1 chooses the automatic radius (1.4+).
proc rrect*(x, y, width, height, color: int, radius = -1,
    exponent = 2.0) {.importc, nodecl.}
## Draw a rounded rectangle outline (1.4+).
proc rrectb*(x, y, width, height, color: int, radius = -1,
    exponent = 2.0) {.importc, nodecl.}
## Draw a filled circle centered at x,y.
proc circ*(x, y, radius, color: int) {.importc, nodecl.}
## Draw a circle outline centered at x,y.
proc circb*(x, y, radius, color: int) {.importc, nodecl.}
## Draw a filled ellipse with horizontal and vertical radii a,b.
proc elli*(x, y, a, b, color: int) {.importc, nodecl.}
## Draw an ellipse outline with horizontal and vertical radii a,b.
proc ellib*(x, y, a, b, color: int) {.importc, nodecl.}
## Flood-fill from x,y; optionally stop at borderColor.
proc paint*(x, y, color: int, borderColor = -1) {.importc, nodecl.}
## Draw a filled triangle using three screen vertices.
proc tri*(x1, y1, x2, y2, x3, y3: float, color: int) {.importc, nodecl.}
## Draw a triangle outline using three screen vertices.
proc trib*(x1, y1, x2, y2, x3, y3: float, color: int) {.importc, nodecl.}
## Draw a sprite; colorKey is one transparent color or a sequence of colors.
## Flip and rotation are 0..3; width and height are measured in sprites.
proc spr*(id, x, y: int, colorKey = -1, scale = 1, flip = 0,
    rotate = 0, width = 1, height = 1) {.importc, nodecl.}
proc spr*(id, x, y: int, colorKey: seq[int], scale = 1, flip = 0,
    rotate = 0, width = 1, height = 1) {.importc, nodecl.}
## Draw map cells at screen position sx,sy. Remap returns a tile number or
## @[tile, flip, rotate]; use a top-level {.nimcall.} proc, not a closure.
## colorKey may be one transparent color or a sequence; -1 draws opaque.
proc map*(x = 0, y = 0, width = 30, height = 17, sx = 0, sy = 0,
    colorKey = -1, scale = 1, remap: MapRemap = nil) {.importc, nodecl.}
proc map*(x, y, width, height, sx, sy: int, colorKey: seq[int],
    scale = 1, remap: MapRemap = nil) {.importc, nodecl.}
proc map*(x, y, width, height, sx, sy, colorKey, scale: int,
    remap: MapRemapTransform) {.importc, nodecl.}
proc map*(x, y, width, height, sx, sy: int, colorKey: seq[int], scale: int,
    remap: MapRemapTransform) {.importc, nodecl.}
## Draw a textured triangle. Source 0/1/2 selects tiles/map/screen; colorKey
## can be one color or a sequence. Supply all three depths for perspective.
proc ttri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    texsrc = 0, colorKey = -1) {.importc, nodecl.}
proc ttri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    texsrc: int, colorKey: seq[int]) {.importc, nodecl.}
proc ttri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    texsrc, colorKey: int, z1, z2, z3: float) {.importc, nodecl.}
proc ttri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    texsrc: int, colorKey: seq[int], z1, z2, z3: float) {.importc, nodecl.}
## Deprecated textured triangle API; only available in builds with legacy APIs.
proc textri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    useMap: bool, colorKey: int) {.importc, nodecl.}
proc textri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: float,
    useMap: bool, colorKey: seq[int]) {.importc, nodecl.}
## Print system-font text and return its pixel width; use cstring for Nim text.
proc ticPrint*(text: cstring, x = 0, y = 0): int {.
    importc: "print", nodecl, discardable.}
proc ticPrint*(text: cstring, x, y, color: int, fixed = false, scale = 1,
    smallFont = false): int {.importc: "print", nodecl, discardable.}
## Print text using sprite font data and return its pixel width.
proc font*(text: cstring, x, y, colorKey: int, width = 8, height = 8,
    fixed = false, scale = 1, alt = false): int {.importc, nodecl, discardable.}

# Sound and audio analysis

## Play a music track; omit track or use -1 to stop playback.
proc music*(track = -1, frame = -1, row = -1, loop = true,
    sustain = false, tempo = -1, speed = -1) {.importc, nodecl.}
## Play an SFX using its editor note and speed, or use -1 to stop channel 0.
proc sfx*(id: int) {.importc, nodecl.}
## Play an SFX with a numeric note or cstring note name (e.g. "C#4").
## Duration is in frames, channel is 0..3, and volume is 0..15 or @[left,right].
## Omit speed to retain the editor's speed; use id -1 to stop a channel.
proc sfx*(id: int, note: int | cstring, duration = -1, channel = 0,
    volume = 15) {.importc, nodecl.}
proc sfx*(id: int, note: int | cstring, duration, channel, volume,
    speed: int) {.importc, nodecl.}
proc sfx*(id: int, note: int | cstring, duration, channel: int,
    volume: seq[int]) {.importc, nodecl.}
proc sfx*(id: int, note: int | cstring, duration, channel: int,
    volume: seq[int], speed: int) {.importc, nodecl.}
## Play the editor note at a chosen channel/duration without overriding speed.
proc sfxDefault*(id: int, duration = -1, channel = 0, volume = 15) {.
    importjs: "sfx(#, undefined, #, #, #)".}
proc sfxDefault*(id, duration, channel, volume, speed: int) {.
    importjs: "sfx(#, undefined, #, #, #, #)".}
proc sfxDefault*(id, duration, channel: int, volume: seq[int]) {.
    importjs: "sfx(#, undefined, #, #, #)".}
proc sfxDefault*(id, duration, channel: int, volume: seq[int], speed: int) {.
    importjs: "sfx(#, undefined, #, #, #, #)".}
## Read normalized FFT magnitude for one bin or the sum over a bin range.
## All FFT and VQT functions require TIC-80 started with --fft.
proc fft*(first: int, last = -1): float {.importc, nodecl.}
## Read smoothed normalized FFT magnitude for a bin or range.
proc ffts*(first: int, last = -1): float {.importc, nodecl.}
## Read raw FFT magnitude for a bin or range (1.3+).
proc fftr*(first: int, last = -1): float {.importc, nodecl.}
## Read smoothed raw FFT magnitude for a bin or range (1.3+).
proc fftrs*(first: int, last = -1): float {.importc, nodecl.}
## Read normalized VQT magnitude for bin 0..119 (1.3+).
proc vqt*(bin: int): float {.importc, nodecl.}
## Read smoothed normalized VQT magnitude.
proc vqts*(bin: int): float {.importc, nodecl.}
## Read raw VQT magnitude.
proc vqtr*(bin: int): float {.importc, nodecl.}
## Read smoothed raw VQT magnitude.
proc vqtrs*(bin: int): float {.importc, nodecl.}
## Read normalized, spectrally whitened VQT magnitude.
proc vqtw*(bin: int): float {.importc, nodecl.}
## Read smoothed, normalized and whitened VQT magnitude.
proc vqtsw*(bin: int): float {.importc, nodecl.}
## Read raw, whitened VQT magnitude.
proc vqtrw*(bin: int): float {.importc, nodecl.}
## Read smoothed, raw and whitened VQT magnitude.
proc vqtrsw*(bin: int): float {.importc, nodecl.}

# Memory, map data, and sprite flags

## Read RAM at address using 1, 2, 4 or 8 bits per value (default 8).
proc peek*(address: int, bits = 8): int {.importc, nodecl.}
## Read one bit using a bit address.
proc peek1*(address: int): int {.importc, nodecl.}
## Read two bits using a 2-bit address.
proc peek2*(address: int): int {.importc, nodecl.}
## Read four bits using a nibble address.
proc peek4*(address: int): int {.importc, nodecl.}
## Write RAM at address using 1, 2, 4 or 8 bits per value (default 8).
proc poke*(address, value: int, bits = 8) {.importc, nodecl.}
## Write one bit using a bit address.
proc poke1*(address, value: int) {.importc, nodecl.}
## Write two bits using a 2-bit address.
proc poke2*(address, value: int) {.importc, nodecl.}
## Write four bits using a nibble address.
proc poke4*(address, value: int) {.importc, nodecl.}
## Copy size bytes between TIC-80 RAM addresses.
proc memcpy*(dest, src, size: int) {.importc, nodecl.}
## Fill size bytes of TIC-80 RAM with value.
proc memset*(dest, value, size: int) {.importc, nodecl.}
## Read a persistent 32-bit slot, or write a value and return its previous
## value. JavaScript returns the stored bits as a signed int32.
proc pmem*(index: int): int32 {.importc, nodecl.}
proc pmem*(index: int, value: int32): int32 {.importc, nodecl, discardable.}
## Synchronize selected sections (mask, 0 means all) between RAM and a cart
## bank; toCart selects RAM-to-cartridge instead of cartridge-to-RAM.
proc sync*(mask = 0, bank = 0, toCart = false) {.importc, nodecl.}
## Get the current video bank, or select bank 0/1 and return the previous bank.
proc vbank*(): int {.importc, nodecl.}
proc vbank*(bank: int): int {.importc, nodecl, discardable.}
## Read a map cell's tile index.
proc mget*(x, y: int): int {.importc, nodecl.}
## Set a map cell's tile index.
proc mset*(x, y, tile: int) {.importc, nodecl.}
## Read a sprite's flag (0..7).
proc fget*(sprite, flag: int): bool {.importc, nodecl.}
## Set or clear a sprite's flag (0..7).
proc fset*(sprite, flag: int, value: bool) {.importc, nodecl.}

# System

## Stop the cartridge and return to the console.
proc exit*() {.importc, nodecl.}
## Reset the cartridge to its initial state.
proc reset*() {.importc, nodecl.}
## Return milliseconds elapsed since the cartridge started.
proc time*(): float {.importc, nodecl.}
## Return the current Unix timestamp in seconds.
proc tstamp*(): int32 {.importc, nodecl.}
## Write text to the TIC-80 console using a palette color.
proc trace*(text: cstring, color = 15) {.importc, nodecl.}
