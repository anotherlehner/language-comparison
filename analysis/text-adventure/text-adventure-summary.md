# Text Adventure Feature Summary

| File | Rooms | Exits | Items | Look | Drop | Inventory | TUI | Notes |
|---|---|---|---|---|---|---|---|---|
| `adventure.c` | Yes | Yes | Yes | Yes | Yes | Yes | No | C implementation with a connected room map and item commands. |
| `adventure.coffee` | Yes | Yes | Yes | Yes | Yes | Yes | No | CoffeeScript 2 implementation using the shared world data and command set. |
| `adventure.dart` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added a direct `look` command and item dropping. |
| `adventure.ex` | Yes | Yes | Yes | Yes | Yes | Yes | No | Look now reports room items and exits; `drop` is supported. |
| `adventure.fnl` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes the complete room, movement, item, and inventory command set. |
| `adventure.fs` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added usable item dropping. |
| `adventure.gleam` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes the complete feature set. |
| `adventure.go` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added items, take, look details, drop, and inventory support. |
| `adventure.hx` | Yes | Yes | Yes | Yes | Yes | Yes | No | Haxe implementation using the standard JSON and system I/O APIs. |
| `adventure.html` | Yes | Yes | Yes | Yes | Yes | Yes | No | Browser/canvas adventure; look now includes items/exits and drop is supported. |
| `adventure.hs` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added usable item dropping and inventory handling. |
| `adventure.io` | Yes | Yes | Yes | Yes | Yes | Yes | No | Io implementation using its built-in JSON parser and shared world data. |
| `adventure.java` | Yes | Yes | Yes | Yes | Yes | Yes | No | Java 25 compact source-file implementation using the shared world data and command set. |
| `adventure.inform7` | Yes | Yes | Yes | Yes | Yes | Yes | No | Native Inform 7 item and command handling; corrected the foyer connection. |
| `adventure.janet` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added command dispatch for drop and consistent inventory lookup. |
| `adventure.jl` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added usable item dropping while retaining Julia room and inventory behavior. |
| `adventure.js` | Yes | Yes | Yes | Yes | Yes | Yes | No | Plain JavaScript implementation, runnable with Node.js. |
| `adventure.lisp` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added usable item dropping. |
| `adventure.ml` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added room item state, take, drop, and inventory commands. |
| `adventure.moon` | Yes | Yes | Yes | Yes | Yes | Yes | No | MoonScript implementation using Lua JSON and system I/O APIs. |
| `adventure.nim` | Yes | Yes | Yes | Yes | Yes | Yes | No | Nim implementation using the standard JSON and collections modules. |
| `adventure.pl` | Yes | Yes | Yes | Yes | Yes | Yes | No | Perl implementation with look, item, drop, inventory, and movement commands. |
| `adventure.purs` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added usable item dropping. |
| `adventure.py` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added a drop command. |
| `adventure.rb` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes room, exit, item, look, drop, and inventory commands. |
| `adventure.res` | Yes | Yes | Yes | Yes | Yes | Yes | No | Look now reports available exits. |
| `adventure.roc` | Yes | Yes | Yes | Yes | Yes | Yes | No | Roc implementation using the shared world data and basic-cli. |
| `adventure.rs` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added an itemized key, take, look, drop, and inventory commands. |
| `adventure.scala` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes the complete feature set. |
| `adventure.sml` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes the complete feature set. |
| `adventure.tl` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added drop and multiword item arguments. |
| `adventure.ts` | Yes | Yes | Yes | Yes | Yes | Yes | No | Added item dropping. |
| `adventure.yue` | Yes | Yes | Yes | Yes | Yes | Yes | No | YueScript implementation using Lua JSON and system I/O APIs. |
| `tui/adventure.tui.c` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | ncurses interface with a scrolling log and command input. |
| `tui/adventure.tui.fs` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Terminal UI with the complete command and item feature set. |
| `tui/adventure.tui.go` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Terminal UI with rooms, exits, items, look, drop, and inventory. |
| `tui/adventure.tui.js` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | JavaScript version of the Blessed TUI; requires `blessed` in Node's module search path. |
| `tui/adventure.tui.ml` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | OCaml terminal UI with complete game commands. |
| `tui/adventure.tui.rb` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Ruby terminal UI with the complete feature set. |
| `tui/adventure.tui.rs` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Ratatui interface with a complete room/item command model. |
| `tui/adventure.tui.sml` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Terminal UI with complete item, look, drop, and inventory support. |
| `tui/adventure.tui.ts` | Yes | Yes | Yes | Yes | Yes | Yes | Yes | Blessed terminal UI with the complete feature set. |
| `adventure.zig` | Yes | Yes | Yes | Yes | Yes | Yes | No | Includes room, exit, item, look, drop, and inventory commands. |

Build the C TUI with `tui/build-adventure.tui.c.sh` (requires ncurses development headers and library). Use Page Up and Page Down to scroll the log; Escape or Ctrl-C exits.

The JavaScript TUI uses the `blessed` dependency from the TypeScript project. After installing that project's dependencies, run it from the `tui` folder with `NODE_PATH=../adventure-ts/node_modules node adventure.tui.js`.

## Shared data and layout

The top-level `adventure.*` programs load their world and messages from `data.json` (run them from this folder). `conformance/script.txt` and `conformance/expected.txt` hold a play transcript and the Python reference output: `<run command> < conformance/script.txt | diff - conformance/expected.txt` must print nothing. JSON libraries, hand-rolled parsers and project manifests live in `lib/` (see each language's README or run script there) so they are not counted by `info.py`. `adventure.html` is in `other/` and the terminal-UI programs are in `tui/`.

Run the JavaScript version with `node adventure.js`; its conformance tests run with `node --test conformance/test-adventure-js.js`.

Run the Java 25 version with `java adventure.java`.
