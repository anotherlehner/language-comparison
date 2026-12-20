# Moonscript + LÖVE tic-tac-toe

A Moonscript port of the Lua LÖVE game. You play `X` and move first; the
computer plays `O` in a random empty cell.

## Requirements

Install [Moonscript](https://moonscript.org/), [Lua](https://www.lua.org/),
[LÖVE](https://love2d.org/), and Make.

## Run

From this directory:

```sh
make run
```

This compiles the `.moon` sources into Lua in `build/` and launches LÖVE.
Click an empty cell, or type a coordinate and press Enter. Rows `a` to `c`
go from top to bottom; columns `1` to `3` go from left to right. Case and
ASCII whitespace are ignored, and the comma is optional: `a,1`, `A 1`,
`A,   1`, and `1 A` all select the top-left cell. Non-ASCII text is ignored.
Click Restart or press F2 to start a new game; press Escape to quit.

## Test

```sh
make test
```

The tests cover the game rules, coordinate parsing, and simulated LÖVE input
callbacks without opening a window.
