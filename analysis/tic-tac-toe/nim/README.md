# Nim tic-tac-toe

You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install [Nim](https://nim-lang.org/install.html) (tested with Nim 2.4).
From this directory, compile and run:

```sh
mkdir -p build
nim c -r --out:build/tic_tac_toe main.nim
```

Rows `a` to `c` go from top to bottom; columns `1` to `3` go from left to
right. Enter the row and column in either order. Case and ASCII whitespace
are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A` all
select the top-left cell. Press Ctrl+C to quit.

## Test

```sh
mkdir -p build
nim c -r --out:build/test_game test_game.nim
```
