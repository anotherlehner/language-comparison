# Unison tic-tac-toe

The local UCM codebase contains the project `tictactoe` on branch `main`.
You play `X` and move first; the computer plays `O` in a random empty cell.

## Run

Install [Unison](https://www.unison-lang.org/docs/quickstart/) (tested with
UCM 2.0.2). From this directory, run the saved project:

```sh
ucm --codebase . run 'tictactoe/main:.main'
```

Rows `a` to `c` go from top to bottom; columns `1` to `3` go from left to
right. Enter the row and column in either order. Case and whitespace are
ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A`
all select the top-left cell. Press Ctrl+C to quit.

## Test and develop

Start the UCM in the project:

```sh
ucm --codebase . -p tictactoe/main
```

In the UCM, run `test tests`. After editing `tictactoe.u`, use
`load tictactoe.u`, then `update` to save the definitions to the codebase;
run `test tests` again.

The `.unison` directory is the local UCM database and is ignored by Git. To
recreate it from the source in a fresh checkout, start `ucm --codebase-create .`,
then enter these commands in the UCM:

```text
project.create tictactoe
load tictactoe.u
update
test tests
```

Creating the project fetches the Unison base library.
