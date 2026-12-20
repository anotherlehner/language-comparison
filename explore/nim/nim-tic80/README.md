# Nim TIC-80 cartridge

Requires Make, Nim with its JavaScript backend, and Python 3. Run `make` to
compile `src/main.nim` to `build/main.js` and insert the complete JavaScript
output between the markers in `tic80/nim.js`. Everything outside the markers,
including cartridge assets, is preserved. The `tic80` directory must contain
the existing cartridge with exactly one ordered pair of marker lines.

Open or reload `nim.js` in TIC-80 and run it. Use the directional buttons to
move the sprite. Edit the game in Nim, not between the markers, because the
next build replaces that section.

`src/tic80.nim` is a standalone module for Nim's JavaScript backend: copy it
into another project and `import tic80`. Its documented bindings cover the
cartridge API; availability of newer functions depends on the TIC-80 version.
Pass Nim strings as `cstring` to text APIs, and define cartridge callbacks such
as `TIC` with `exportc`. `ticPrint` names TIC-80's `print` function. See the
[TIC-80 API documentation](https://github.com/nesbox/TIC-80/wiki/API) for
parameter details and version requirements.

Run `make test` to build and test deployment and cartridge behavior with
stubbed TIC-80 APIs, including the bindings. The tests also require Node.js.
