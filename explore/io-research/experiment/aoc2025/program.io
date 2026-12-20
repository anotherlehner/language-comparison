SafeDial := Object clone do(
    solvePart1 := method(lines,
        pos := 50
        zeroEndings := 0

        lines foreach(line,
            trimmed := line asMutable strip
            if(trimmed size > 0,
                dir := trimmed at(0) asCharacter
                steps := trimmed exclusiveSlice(1) asNumber

                if(dir == "L",
                    pos = pos - steps,
                    pos = pos + steps
                )

                // Normalize into 0..99 (Io's % can stay negative for negative operands)
                pos = pos % 100
                if(pos < 0, pos = pos + 100)

                if(pos == 0,
                    zeroEndings = zeroEndings + 1
                )
            )
        )

        zeroEndings
    )
)

inputPath := "input.txt"
file := File with(inputPath)

if(file exists,
    lines := file openForReading readLines
    file close
    ans := SafeDial solvePart1(lines)
    ("Part 1 password: " .. ans) println,
    ("Could not find " .. inputPath) println
)
