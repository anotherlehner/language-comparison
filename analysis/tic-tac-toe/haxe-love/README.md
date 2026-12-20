# Haxe + LÖVE tic-tac-toe

The game logic and callbacks are written in Haxe and compiled to Lua 5.1 for
LÖVE's LuaJIT runtime.

## Requirements

Install Haxe 4.3 or newer, Lua, Make, and [LÖVE](https://love2d.org/).

## Build and run

```sh
make run
```

The Haxe compiler writes `build/main.lua`, and the LÖVE configuration is
copied to `build/conf.lua`. `make run` launches that directory with LÖVE. You
can also build without launching with `make build`.

Click an empty cell, or type a coordinate and press Enter. Rows `a` to `c` go
from top to bottom; columns `1` to `3` go from left to right. Case and
whitespace are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`,
and `1 A` all select the top-left cell. Click Restart or press F2 to start a
new game; press Escape to quit.

## Test

```sh
make test
```

The Haxe tests cover game rules and coordinate parsing. A Lua smoke test loads
the compiled app with stubbed LÖVE callbacks, exercising its drawing and input
handlers without opening a window.
