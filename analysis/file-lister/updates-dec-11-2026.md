# File Lister Updates — December 11, 2026

## Arturo

- `file-lister.art`: Inlined the file-type label selection into the output expression, removing the temporary binding.

## C

- `file-lister.c`: Removed comments and an unused include, made the listing helper file-local, and used explicit `void` parameters.

## C#

- `file-lister.cs`: Removed explanatory comments.

## C++

- `file-lister.cpp`: Removed comments and unused headers, added the direct string header, and used newline characters instead of flushing with `std::endl`.

## Chicken Scheme

- `file-lister.chicken.scm`: Removed comments and simplified whitespace and control-flow formatting.

## Clojure

- `file-lister.clj`: Removed comments.

## ClojureScript

- `file-lister.cljs`: Removed comments.

## Dart

- `file-lister.dart`, `file-lister.async.dart`: Replaced verbose map callbacks with concise expressions and used a sort cascade.

## Elixir

- `file-lister.ex`: No changes; left as-is.

## Erlang

- `file-lister.erl`: Removed comments and simplified the `lists:foreach` call.

## F#

- `file-lister.async.fs`: Removed an unused namespace and streamlined the directory-entry pipeline.
- `file-lister.fs`: Marked the unused entry-point argument explicitly.
- `file-lister.nodejs.fs`: No changes; left as-is.

## Gambit Scheme

- `file-lister.gambit.scm`: No changes; left as-is.

## Gleam

- `file-lister.gleam`, `file-lister.nodejs.gleam`: No changes; left as-is.

## Go

- `file-lister.go`: No changes; left as-is.

## Groovy

- `file-lister.groovy`: Replaced a coercion with the idiomatic `toFile()` conversion.

## Haskell

- `file-lister.hs`: No changes; left as-is.

## Io

- `file-lister.io`: No changes; left as-is.

## Janet

- `file-lister.janet`: Removed the function docstring and cleaned up whitespace.

## Java

- `file-lister.java`: Removed comments, used `Path.of`, sorted entries, and simplified stream processing and error output.
- `file-lister.jdk25.java`: Sorted entries and combined filename mapping with stream processing.

## Julia

- `file-lister.jl`: No changes; left as-is.

## Kotlin

- `file-lister.kt`: No changes; left as-is.

## Lean

- `file-lister.lean`: No changes; left as-is.

## Common Lisp

- `file-lister.lisp`: No changes; left as-is.

## Lua

- `file-lister.lua`: No changes; left as-is.

## Mojo

- `file-lister.mojo`: No changes; left as-is.

## Nim

- `file-lister.nim`: Removed comments and narrowed the handler to operating-system errors.

## OCaml

- `file-lister.ml`, `file-lister2.ml`: No changes; left as-is.

## Prolog

- `file-lister.prolog`: Removed comments and cleaned up spacing.

## PureScript

- `file-lister.async.purs`: Removed unused imports.
- `file-lister.purs`: No changes; left as-is.

## Python

- `file-lister.py`: No changes; left as-is.
- `lister-info.py`: Reports metrics only for `file-lister.*` programs and provides JSON output for the chart.
- `lister-chart.py`: Added a 1920×1080 grouped bar chart for all three metrics across the 15 shortest programs.
- `requirements.txt`: Added Matplotlib for PNG chart rendering.

## Racket

- `file-lister.rkt`: No changes; left as-is.

## ReScript

- `file-lister.errorhandling.res`: Removed comments and simplified the array-processing pipeline.
- `file-lister.async.res`, `file-lister.res`: No changes; left as-is.

## Ruby

- `file-lister.rb`: Adopted two-space indentation and used `Dir.children` to list entries without dot entries.

## Rust

- `file-lister.rs`: Propagated directory-entry read errors instead of silently skipping them and sorted filename values directly.

## Scala

- `file-lister.scala`: Ensured the directory stream is closed with `Using.resource` and narrowed error handling to `IOException`.

## Smalltalk

- `file-lister.st`: No changes; left as-is.

## Standard ML

- `file-lister.sml`: No changes; left as-is.

## TypeScript

- `file-lister.ts`: Handled caught values as `unknown` and converted non-`Error` values safely.

## Unison

- `file-lister.u`: No changes; left as-is.

## Zig

- `file-lister.zig`: Removed comments and unused allocator setup, and enabled directory iteration when opening the directory.
