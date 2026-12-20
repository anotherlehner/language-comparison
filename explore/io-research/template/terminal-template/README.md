# Io terminal template

Edit `main.io`, then run:

```sh
./build.sh
mkdir -p "$HOME/bin"
cp dist/terminal-template "$HOME/bin/terminal-template"
```

The default script name is the directory containing `build.sh`: for example, a
project directory named `fancy` produces `dist/fancy`. To choose another name,
run `./build.sh somethingelse` to produce `dist/somethingelse`. The name must
be a single filename, not a path. Copy the corresponding file into `~/bin`.

With `$HOME/bin` on your `PATH`, run the installed script from any directory. The generated
executable is a single shell script containing the Io program and the
repository's `io_static.wasm`; it does not need the source files at runtime.
It requires Wasmtime, a POSIX shell, `base64 -d`, and `mktemp` on the target
machine. Build again after changing the program or VM.

Arguments are available through `System args`: the first item is the temporary
script path, followed by the arguments passed to the script. Standard input and
output are passed through. Io can access the caller's current directory and
the temporary extraction directory; Wasmtime does not grant access to other
directories. The single-file bundle includes only `main.io`, not other Io
source files or assets.
