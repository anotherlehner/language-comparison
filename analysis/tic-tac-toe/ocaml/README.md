# OCaml tic-tac-toe

You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install OCaml and Dune (tested with OCaml 5.4 and Dune 3.25). From this
directory, run:

```sh
dune exec ./main.exe
```

Rows `a` to `c` go from top to bottom; columns `1` to `3` go from left to
right. Enter the row and column in either order. Case and whitespace are
ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A`
all select the top-left cell. Press Ctrl+C to quit.

## Test

```sh
dune runtest
```
