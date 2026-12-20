// 1. Replace the Direction algebraic type & match with prototype polymorphism
Direction := Object clone do(
    sign := 0
)
Left := Direction clone do(
    sign := -1
)
Right := Direction clone do(
    sign := 1
)

// Small data object to hold a (Direction, int) pair
Turn := Object clone do(
    direction := nil
    steps := 0
    with := method(dir, num,
        self clone do(
            direction = dir
            steps = num
        )
    )
)

// 2. Parse a single input line
parseLine := method(rawLine,
    line := rawLine strip
    if(line size < 2,
        Exception raise("Input line too short: " .. line)
    )

    numStr := line exSlice(1)
    num := numStr asNumber
    if(num isNan,
        Exception raise("Could not parse number from line: " .. line)
    )

    // exSlice(0, 1) returns a 1-char Sequence; line at(0) would return an ASCII integer
    code := line exSlice(0, 1)
    dir := if(code == "L",
        Left,
        if(code == "R",
            Right,
            Exception raise("Invalid direction code '" .. code .. "'. Expected 'L' or 'R'.")
        )
    )

    Turn with(dir, num)
)

// 3. Load and parse the file with Io's try/catch messages
loadFile := method(filePath,
    result := list()
    e := try(
        file := File with(filePath) openForReading
        lines := file readLines
        file close
        result = lines map(line, parseLine(line))
    )
    e catch(Exception,
        File standardError write(e error .. "\n")
        return list()
    )
    result
)

// 4. Fold/iterate over the turns
enterCombination := method(turns,
    scale := 50
    passedZero := 0

    turns foreach(turn,
        newScaleRaw := scale + (turn direction sign * turn steps)
        scale = ((newScaleRaw % 100) + 100) % 100
        if(scale == 0, passedZero = passedZero + 1)
    )

    writeln("Scale: ", scale, ", passed zero: ", passedZero, " times.")
)

// 5. Entry point
main := method(
    turns := loadFile("input2.txt")
    if(turns isEmpty,
        writeln("The resulting list is empty."),
        writeln("Starting combination entry...")
        enterCombination(turns)
    )
)

main