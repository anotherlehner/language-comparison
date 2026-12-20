# LÖVE tic-tac-toe

You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install [LÖVE](https://love2d.org/) (tested with LÖVE 11.5). From this
directory, run:

```sh
love .
```

Click an empty cell, or type a coordinate and press Enter. Rows `a` to `c`
go from top to bottom; columns `1` to `3` go from left to right. Case and
whitespace are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`,
and `1 A` all select the top-left cell. Click Restart or press F2 to start a
new game; press Escape to quit.

## Test

With Lua 5.3 or newer installed, run:

```sh
lua test.lua
```

The tests cover the game rules, coordinate parsing, and simulated LÖVE input
callbacks without opening a window.
