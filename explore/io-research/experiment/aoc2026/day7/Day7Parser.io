// Parses lines of the forms
//   A is at X,Y
//   A is +X,+Y from B
//   A is between B and C
// into a Map of identifier -> Assignment/Offset/Between.
//
// Method: split each line into whitespace tokens and dispatch on the shape
// (token count and keyword positions). Parsing is purely syntactic; references
// to other identifiers are kept as names, so forward references are fine and
// are resolved later via each object's resolve method.
Day7Parser := Object clone do(
    // Parses "X,Y" (signs allowed) into a Coordinate (x as row, y as column).
    parseCoordinate := method(text,
        parts := text split(",")
        if(parts size != 2, Exception raise("Bad coordinate: " .. text))
        nums := parts map(p,
            n := p asNumber
            if(n isNan, Exception raise("Bad coordinate: " .. text))
            n
        )
        Coordinate with(nums at(0), nums at(1))
    )

    parseLine := method(line,
        t := line asMutable strip split
        if(t size < 4 or t at(1) != "is", Exception raise("Bad line: " .. line))
        id := t at(0)
        if(t size == 4 and t at(2) == "at",
            return Assignment with(id, parseCoordinate(t at(3)))
        )
        if(t size == 5 and t at(3) == "from",
            return Offset with(id, parseCoordinate(t at(2)), t at(4))
        )
        if(t size == 6 and t at(2) == "between" and t at(4) == "and",
            return Between with(id, t at(3), t at(5))
        )
        Exception raise("Bad line: " .. line)
    )

    parse := method(fileName,
        objects := Map clone
        AoC loadFileLines(fileName) foreach(line,
            if(line asMutable strip size == 0, continue)
            obj := parseLine(line)
            // if(objects hasKey(obj id), Exception raise("Duplicate identifier: " .. obj id .. " (line: " .. line .. ")"))
            // if(objects hasKey(obj id)
            //     writeln("Duplicate identifier: " .. obj id .. " (line: " .. line .. "), ignoring duplicate"),
            //     objects atPut(obj id, obj)
            // )
            // TODO: there seems to be a problem in the `objects hasKey` check because it's finding
            //       duplicate entries that are not duplicates
            objects atPut(obj id, obj)
        )
        objects
    )
)
