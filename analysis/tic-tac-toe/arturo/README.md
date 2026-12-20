# Art-tac-toe

A terminal tic-tac-toe game written in [Arturo](https://arturo-lang.io/).
You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install Arturo (tested with version 0.10.0), then from this directory run:

```sh
arturo main.art
```

Rows `a` to `c` go from top to bottom; columns `1` to `3` go from left to
right. Enter the row and column in either order. Case and whitespace are
ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A`
all select the top-left cell. Press Ctrl+C to quit.

## Test

```sh
arturo test.art
```
