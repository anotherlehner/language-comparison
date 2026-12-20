args := System args

if(args size != 2,
    writeln("Usage: ", args at(0), " <input-file>"),
    DayN printReachableSum(args at(1))
)
