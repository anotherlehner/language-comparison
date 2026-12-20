# Fennel + LÖVE tic-tac-toe

A Fennel port of the Lua LÖVE game. You play `X` and move first; the computer
plays `O` in a random empty cell.

## Run

Install [Fennel](https://fennel-lang.org/setup), [LÖVE](https://love2d.org/),
and Make (tested with Fennel 1.6.1 and LÖVE 11.5). From this directory:

```sh
make run
```

This compiles the `.fnl` sources to Lua in `build/` and launches LÖVE.
Click an empty cell, or type a coordinate and press Enter. Rows `a` to `c`
go from top to bottom; columns `1` to `3` go from left to right. Case and
whitespace are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`,
and `1 A` all select the top-left cell. Click Restart or press F2 to start a
new game; press Escape to quit.

## Test

```sh
make test
```
