# Text-adventure language report

Languages compared: 34 (shortest program per language by non-whitespace characters).
Every measure is lower-is-better. Each is min-max normalized to 0-1 (1 = best) across the languages being ranked, then combined using the weights in `preference-metric-weights.json`.

## Overall ranking

| # | Language | Typing | Paradigm | Score |
|---|---|---|---|---|
| 1 | CoffeeScript | dynamic | multi | 0.893 |
| 2 | Arturo | dynamic | multi | 0.849 |
| 3 | MoonScript | dynamic | multi | 0.812 |
| 4 | YueScript | dynamic | multi | 0.812 |
| 5 | Ruby | dynamic | multi | 0.786 |
| 6 | Julia | dynamic | multi | 0.746 |
| 7 | Python | dynamic | multi | 0.723 |
| 8 | Nim | static | multi | 0.721 |
| 9 | Io | dynamic | multi | 0.721 |
| 10 | Lua | dynamic | imperative | 0.720 |
| 11 | Scala | static | multi | 0.720 |
| 12 | JavaScript | dynamic | multi | 0.711 |
| 13 | Dart | static | imperative | 0.657 |
| 14 | Haxe | static | multi | 0.645 |
| 15 | Janet | dynamic | multi | 0.642 |
| 16 | Teal | static | imperative | 0.624 |
| 17 | OCaml | static | functional | 0.612 |
| 18 | Fennel | dynamic | multi | 0.593 |
| 19 | TypeScript | static | multi | 0.585 |
| 20 | Go | static | imperative | 0.579 |
| 21 | F# | static | functional | 0.528 |
| 22 | Unison | static | functional | 0.527 |
| 23 | Elixir | dynamic | functional | 0.506 |
| 24 | Roc | static | functional | 0.504 |
| 25 | Haskell | static | functional | 0.500 |
| 26 | Common Lisp | dynamic | multi | 0.479 |
| 27 | ReScript | static | functional | 0.457 |
| 28 | PureScript | static | functional | 0.402 |
| 29 | Standard ML | static | functional | 0.399 |
| 30 | Rust | static | multi | 0.397 |
| 31 | Zig | static | imperative | 0.269 |
| 32 | C | static | imperative | 0.253 |
| 33 | Gleam | static | functional | 0.251 |
| 34 | Java | static | multi | 0.134 |

## Rankings by goal

Scores are re-normalized within each group, so they are not comparable to the overall scores. Edit `language-categories.json` to change group membership.

### Simplest dynamically typed language

| # | Language | Typing | Paradigm | Score |
|---|---|---|---|---|
| 1 | CoffeeScript | dynamic | multi | 0.851 |
| 2 | Arturo | dynamic | multi | 0.812 |
| 3 | MoonScript | dynamic | multi | 0.713 |
| 4 | YueScript | dynamic | multi | 0.713 |
| 5 | Ruby | dynamic | multi | 0.686 |
| 6 | Julia | dynamic | multi | 0.601 |
| 7 | JavaScript | dynamic | multi | 0.571 |
| 8 | Python | dynamic | multi | 0.566 |
| 9 | Io | dynamic | multi | 0.562 |
| 10 | Lua | dynamic | imperative | 0.540 |
| 11 | Janet | dynamic | multi | 0.418 |
| 12 | Fennel | dynamic | multi | 0.360 |
| 13 | Elixir | dynamic | functional | 0.169 |
| 14 | Common Lisp | dynamic | multi | 0.124 |

### Simplest statically typed language

| # | Language | Typing | Paradigm | Score |
|---|---|---|---|---|
| 1 | Scala | static | multi | 0.847 |
| 2 | Nim | static | multi | 0.844 |
| 3 | Dart | static | imperative | 0.779 |
| 4 | Haxe | static | multi | 0.760 |
| 5 | Teal | static | imperative | 0.732 |
| 6 | OCaml | static | functional | 0.704 |
| 7 | Go | static | imperative | 0.683 |
| 8 | TypeScript | static | multi | 0.681 |
| 9 | Unison | static | functional | 0.617 |
| 10 | Roc | static | functional | 0.614 |
| 11 | F# | static | functional | 0.610 |
| 12 | Haskell | static | functional | 0.578 |
| 13 | ReScript | static | functional | 0.538 |
| 14 | Rust | static | multi | 0.475 |
| 15 | Standard ML | static | functional | 0.464 |
| 16 | PureScript | static | functional | 0.444 |
| 17 | Zig | static | imperative | 0.313 |
| 18 | Gleam | static | functional | 0.312 |
| 19 | C | static | imperative | 0.300 |
| 20 | Java | static | multi | 0.141 |

### Simplest statically typed functional / multi-paradigm language

| # | Language | Typing | Paradigm | Score |
|---|---|---|---|---|
| 1 | Nim | static | multi | 0.848 |
| 2 | Scala | static | multi | 0.823 |
| 3 | Haxe | static | multi | 0.744 |
| 4 | OCaml | static | functional | 0.696 |
| 5 | TypeScript | static | multi | 0.678 |
| 6 | F# | static | functional | 0.597 |
| 7 | Roc | static | functional | 0.596 |
| 8 | Unison | static | functional | 0.594 |
| 9 | Haskell | static | functional | 0.544 |
| 10 | ReScript | static | functional | 0.520 |
| 11 | Rust | static | multi | 0.444 |
| 12 | Standard ML | static | functional | 0.419 |
| 13 | PureScript | static | functional | 0.415 |
| 14 | Gleam | static | functional | 0.280 |
| 15 | Java | static | multi | 0.099 |

## Best and worst per measure

| Metric | Weight | Best (lowest) | Worst (highest) |
|---|---|---|---|
| Non-ws lines | 1 | Arturo (87) | Gleam (348) |
| Non-ws chars | 1 | Arturo (2248) | Zig (7623) |
| Non-alnum chars | 2 | CoffeeScript (1070) | Java (5709) |
| Avg SLOC line length | 0.5 | MoonScript (25.98) | Zig (42.70) |
| Halstead Volume | 0.3 | Arturo (4079) | Zig (21326) |
| Program density | 0.3 | Ruby (4.99) | Zig (9.64) |
| SLOC | 1 | Arturo (73) | Java (264) |
| Special-char density | 1 | PureScript (0.15) | Rust (0.26) |
| Distinct operators | 1 | Io (14) | Java (48) |
| Max indent depth | 0.3 | Ruby (3) | Common Lisp (14) |
| Avg indent depth | 0.3 | Zig (1.23) | C (4.53) |

## Sensitivity to weights

Top 3 languages when one measure's weight is multiplied by the factor shown (all other weights unchanged).

| Metric weight changed | x0: top 3 | x0.5: top 3 | x2: top 3 |
|---|---|---|---|
| Non-ws lines | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Non-ws chars | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Non-alnum chars | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Avg SLOC line length | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / MoonScript / YueScript |
| Halstead Volume | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Program density | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| SLOC | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Special-char density | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Distinct operators | CoffeeScript / MoonScript / YueScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Max indent depth | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |
| Avg indent depth | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript | CoffeeScript / Arturo / MoonScript |

Rank range of the current top 5 across all of those scenarios:

| Language | Baseline rank | Best rank | Worst rank |
|---|---|---|---|
| CoffeeScript | 1 | 1 | 1 |
| Arturo | 2 | 2 | 4 |
| MoonScript | 3 | 2 | 3 |
| YueScript | 4 | 3 | 4 |
| Ruby | 5 | 5 | 6 |

## Caveats

- Halstead volume and density come from a lexer, not a parser, and treat each string literal as one token, so languages with long prose strings look lighter than they read.
- Indent depth is indentation relative to the smallest indent in the file; it is misleading for Lisp-style alignment.
- Comment counts are a line-prefix heuristic; block comments are not counted.
- The programs implement the same adventure but were not written to the same style rules, so small score gaps are noise.
