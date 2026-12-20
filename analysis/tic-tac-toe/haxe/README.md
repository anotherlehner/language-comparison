# Haxe tic-tac-toe

You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install [Haxe](https://haxe.org/download/) (tested with Haxe 4.3). From this
directory, run:

```sh
haxe -cp src -main Main --interp
```

Rows `a` to `c` go from top to bottom; columns `1` to `3` go from left to
right. Enter the row and column in either order. Case and ASCII whitespace
are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A` all
select the top-left cell. Press Ctrl+C to quit.

## Test

```sh
haxe -cp src -cp test -main TestGame --interp
```
