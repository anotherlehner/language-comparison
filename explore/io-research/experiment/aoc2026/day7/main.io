args := System args

if (args size != 2) then(
    writeln("Usage: ", args at(0), " <input-file>")
) else (
    DayN run(args at(1))
)
