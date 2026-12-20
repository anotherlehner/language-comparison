args := System args

if (args size != 2) then(
    writeln("Usage: ", args at(0), " <input-file>")
) else (
    // DayN load(args at(1))
    DayN part1(args at(1))
    // DayN part2
)
