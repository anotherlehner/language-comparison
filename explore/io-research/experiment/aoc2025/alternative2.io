Direction := Object clone do(sign := 0)
Left := Direction clone do(sign := -1)
Right := Direction clone do(sign := 1)

parseLine := method(raw,
    line := raw strip
    line size < 2 ifTrue(Exception raise("Input line too short: " .. line))
    num := line exSlice(1) asNumber
    num isNan ifTrue(Exception raise("Could not parse number from line: " .. line))
    code := line exSlice(0, 1)
    dir := if(code == "L", Left, if(code == "R", Right, Exception raise("Invalid direction code '" .. code .. "'. Expected 'L' or 'R'.")))
    list(dir, num)
)

loadFile := method(path,
    f := File with(path) openForReading
    res := f readLines map(l, parseLine(l))
    f close
    res
)

enterCombination := method(turns, scale := 50, zeroCount := 0,
    turns foreach(t,
        scale = (((scale + (t at(0) sign * t at(1))) % 100) + 100) % 100
        if(scale == 0, zeroCount = zeroCount + 1)
    )
    writeln("Scale: ", scale, ", passed zero: ", zeroCount, " times.")
)

turns := try(loadFile("input2.txt"))
if(turns == nil or turns isEmpty, writeln("The resulting list is empty."), writeln("Starting combination entry..."); enterCombination(turns))