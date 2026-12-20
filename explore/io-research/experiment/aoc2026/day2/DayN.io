DayN := AoC clone do(
    cycle := "roygbv"
    cycleLength := cycle size

    load := method(fileName,
        // Load the program from the first line of the input file
        self program := loadFileLines(fileName) at(0)

    )

    // part1 := method(
    //     writeln("Cycle: ", cycle, 
    //         " (Length: ", cycleLength, "), curPosition: ", curPosition, 
    //         " (Character: ", cycle at(curPosition) asCharacter, ")"
    //     )
    //     writeln("Program: ", program)
    //     runProgram
    // )

    // runProgram := method(
    //     program foreach(instr,
    //         writeln("Instruction: ", instr asCharacter)
    //         a := curPosition
    //         b := cycle findSeq(instr asCharacter)
    //         distance := ((b - a) + cycleLength) % cycleLength
    //         if (distance == 0, distance = cycleLength)
    //         writeln("Distance from curPosition: ", distance)
    //         traveled = distance + traveled
    //         writeln("Total traveled: ", traveled)
    //         curPosition = cycle findSeq(instr asCharacter)
    //     )
    // )

    getProgramDistance := method(program,
        curPosition := 0
        traveled := 0
        program foreach(instr,
            a := curPosition
            b := cycle findSeq(instr asCharacter)
            traveled = traveled + getInstrDistance(a, b)
            curPosition = cycle findSeq(instr asCharacter)
        )
        traveled
    )

    getInstrIndex := method(instr,
        cycle findSeq(instr at(0) asCharacter)
    )

    getInstrDistance := method(a, b,
        distance := ((b - a) + cycleLength) % cycleLength
        if (distance == 0, distance = cycleLength)
        distance
    )

    /*
    Sort program so it travels the longest possible distance
    Ex1: "rybryb" -> "rrbbyy" (distance 32)
    Ex2: "vrvbvg" -> "rvvvbg" (distance 33)
    Ex3: "groovyyoyo" distance 55
    Ex4: "roygbvroygbvroygbv" distance 103
    */
    part2 := method(
        // Can you just sort the program and run it? No, it appears not, however,
        // they seem to be sortable in reverse preference. Ie if I'm on r then I
        // should go to another r OR to the next previous color if any remain. So
        // this all means that we're just grouping them all togeter in reverse?
        // REAL: 6175

        // program = "roygbvroygbvroygbv"
        firstChar := "r"
        program = program asList sortBy(block(a, b,
            ca := if(a == firstChar, 7, getInstrIndex(a))
            cb := if(b == firstChar, 7, getInstrIndex(b))
            ca > cb
        ))
        program = program join
        writeln("Program: ", program, " distance: ", getProgramDistance(program))
    )
)
