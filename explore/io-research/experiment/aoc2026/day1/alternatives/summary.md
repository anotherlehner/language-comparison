# Day 1 alternatives summary

Most of these solutions follow the same abstract pattern:
1. count the frequencies (either by a library, built-in, or map)
2. extract the top 3 (either directly from a sorted map or from converted list)
3. multiply the top 3 together (either via fold or reduce or directly)

My favorite in terms of readability are:
1. Ruby (short, sweet, concise)
2. F#/Elixir (very similar in process to ruby but with more glyphs needed)
3. Io (doesn't have the same sweet chained process but is very clean and readable)

Least favorite are the systems languages zig, rust, golang, java.. though I typically wouldn't really call java a systems language. They're all statically typed, maybe that's related? I just find them painfully ugly. Maybe javascript could be included here too. The javascript one could be much nicer with a helper for loading the file and getting the frequencies counted. 

Koka is interesting. It's short like F#/elixir but required a bit more back-and-forth to get simplified. Switched it to loading a file instead of using stdin. I think it could be promising to explore but I'm unsure what effect types and handlers get me from a safety and correctness perspective.
