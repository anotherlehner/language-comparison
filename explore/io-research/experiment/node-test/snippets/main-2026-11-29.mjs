// Node host for the Io guessing game.
// How it works:
//  1. Node loads the WebAssembly build of the Io interpreter (io_static.wasm).
//  2. Node's built-in WASI layer gives the wasm module stdin/stdout/stderr
//     (inherited from this process, so the game plays in your terminal),
//     plus a preopened directory so Io can read the script file.
//  3. Randomness comes from JavaScript (Math.random). The secret number is handed
//     to Io via an environment variable, since Io itself does no random work here.
//  4. Io runs io/game.io, which handles all the prompting and guess reading.
import { readFile } from 'node:fs/promises';
import { WASI } from 'node:wasi';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..', '..');           // project root (holds io_static.wasm)
const ioDir = path.resolve(here, '..', 'io');          // folder with .io scripts

const MAX = 100;
const secret = 1 + Math.floor(Math.random() * MAX);    // random number from JS

const wasi = new WASI({
  version: 'preview1',
  args: ['io', '/io/game.io'],                         // argv for the Io interpreter
  env: { SECRET_NUMBER: String(secret), MAX_NUMBER: String(MAX) },
  preopens: { '/io': ioDir },                          // guest path -> host path
  stdin: 0, stdout: 1, stderr: 2,
});

const wasm = await WebAssembly.compile(await readFile(path.join(root, 'io_static.wasm')));
const instance = await WebAssembly.instantiate(wasm, wasi.getImportObject());
wasi.start(instance);                                  // runs Io's main(); returns when the game ends
