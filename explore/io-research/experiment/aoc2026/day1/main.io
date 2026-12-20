// AoC 2026 Day 1

args := System args
if (args size != 2) then(
    writeln("Usage: ", args at(0), " <input-file>")
) else (
    Day1 load(args at(1))
    writeln("Part 1: ", Day1 part1)
    writeln("Part 2: ", Day1 part2)
)
