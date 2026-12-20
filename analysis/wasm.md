# Languages in `info.py` that can target WebAssembly

The following languages are represented by `language-comparison/analysis/info.py` and have a practical WebAssembly toolchain or WebAssembly runtime.

- C — via clang/LLVM, Emscripten, or WASI SDK
- C++ — via clang/LLVM, Emscripten, or WASI SDK
- C# — via .NET/Blazor
- Clojure — via JVM bytecode toolchains or Clojure-to-Wasm implementations
- Common Lisp — via an existing Lisp implementation compiled to WebAssembly
- Dart — via `dart2wasm`
- F# — via .NET/Blazor
- Go — with `GOOS=js GOARCH=wasm` or a WASI target
- Haskell — via the GHC WebAssembly backend
- Io — via its WASI/WebAssembly VM build
- Java — via toolchains such as TeaVM or CheerpJ
- JavaScript — via JavaScript-to-WebAssembly runtimes such as Javy
- Kotlin — via the Kotlin/Wasm compiler
- Lua — via Lua runtimes compiled to WebAssembly
- Nim — via C/Emscripten or Zig cross-compilation
- OCaml — via `wasm_of_ocaml`
- Perl — via WebPerl or a Perl interpreter compiled to WebAssembly
- Prolog — via SWI-Prolog's WebAssembly build
- Python — via CPython/WebAssembly runtimes such as Pyodide
- Racket — via a Racket runtime compiled to WebAssembly
- Roc — with a `wasm32` target
- Ruby — via ruby.wasm
- Rust — via `rustc`'s WebAssembly targets
- Scala — via JVM bytecode toolchains or experimental Scala/Wasm support
- Scheme — through Scheme implementations that compile or run as WebAssembly
- TypeScript — by compiling to JavaScript and then targeting WebAssembly
- Zig — with the built-in `wasm32-freestanding` or `wasm32-wasi` targets

## WebAssembly languages with pipeline syntax

These languages from the list above provide a forward pipeline operator or
equivalent threading syntax:

- **Clojure** — [`->` and `->>`](https://clojure.org/guides/threading_macros) are built-in threading macros, rather than infix operators.
- **F#** — [`|>`](https://learn.microsoft.com/en-us/dotnet/fsharp/language-reference/symbol-and-operator-reference/) passes a value to the function on its right.
- **Haskell** — [`&`](https://hackage.haskell.org/package/base/docs/Data-Function.html) is reverse application; import it from `Data.Function`.
- **OCaml** — [`|>`](https://ocaml.org/manual/5.4/api/Stdlib.html) is the standard forward application operator.
- **Roc** — [`|>`](https://www.roc-lang.org/tutorial/) passes the value on its left as the first argument to the function on its right.

Related options require a library or experimental tooling:

- **Common Lisp** — [arrows](https://quickref.common-lisp.net/arrows.html) provides `->` and `->>` threading macros.
- **JavaScript** — [Babel's pipeline plugin](https://babeljs.io/docs/babel-plugin-proposal-pipeline-operator/) supports `|>`; the operator is not yet standard JavaScript.
- **Nim** — [nim-pipexp](https://codeberg.org/emanresu3/nim-pipexp) provides a `|` pipeline operator; Nim also supports chaining through method-call syntax.
- **Racket** — the [threading library](https://docs.racket-lang.org/threading/index.html) provides the `~>` macro.
- **Scheme** — [SRFI 197](https://srfi.schemers.org/srfi-197/srfi-197.html) specifies pipeline forms such as `chain`; availability depends on the implementation.
