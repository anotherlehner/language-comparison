# Tic-tac-toe

A terminal game for one player. You are `X` and move first; the computer
plays `O` in a randomly chosen empty cell.

## Requirements

To develop, build, or test: install the [Dart SDK](https://dart.dev/get-dart)
version 3.5 or newer. The packaged executable does not require the SDK.

## Run and play

```sh
dart pub get
dart run bin/tic_tac_toe.dart
```

Rows are `a`, `b`, and `c` from top to bottom; columns are `1`, `2`, and `3`
from left to right. Enter a row and column in either order. Case and whitespace
are ignored, and the comma is optional: `a,1`, `A 1`, `A,   1`, and `1 A`
all select the top-left cell. Press Ctrl+C to quit.

## Test

```sh
dart pub get
dart test
```

## Build, package, and deploy

Build a self-contained native executable for your platform:

```sh
dart pub get
mkdir -p build
dart compile exe bin/tic_tac_toe.dart -o build/tic_tac_toe
./build/tic_tac_toe
```

On Windows, use an output name such as `build\tic_tac_toe.exe` and run it
from a terminal. To deploy, distribute the executable to users and have them
run it in a terminal; no Dart SDK is needed on their machines. Build and test
separately for each target operating system and CPU architecture, on a
compatible machine or build environment. Native executables can still depend
on system libraries and a compatible OS version.

For example, package the Linux/macOS executable in a tarball:

```sh
tar -czf tic-tac-toe.tar.gz -C build tic_tac_toe
```

Recipients can extract it and run `./tic_tac_toe` from a terminal. On Windows,
distribute the `.exe` directly or in a ZIP archive and run it from a terminal.

## Development and hot reload

Standalone Dart command-line programs do not have Flutter's built-in hot
reload. After changing code, stop the running game with Ctrl+C and run
`dart run bin/tic_tac_toe.dart` again; a restart starts a new game. In a
debugger, stop and restart the debug session to pick up changes.
