// The individual operation objects live in operations/.
Importer addSearchPath("operations")

// Turns button words such as "[*7]" into operation objects and runs them.
// The display is a string of digits.
Operations := Object clone do(
    startDisplay := "0"

    parse := method(word,
        inner := word exSlice(1, word size - 1)
        if(inner == "bksp", return BackspaceOperation)
        if(inner == "oct", return OctalOperation)
        if(inner beginsWithSeq("*"), return MultiplyOperation with(inner exSlice(1)))
        if(inner beginsWithSeq("/"), return DivideOperation with(inner exSlice(1)))
        if(inner containsSeq("->"),
            sides := inner split("->")
            return ReplaceOperation with(sides at(0), sides at(1))
        )
        if(inner asNumber isNan not, return PushDigitOperation with(inner))
        Exception raise("Unknown operation: " .. word)
    )

    // Display after running each word of the path in order, from the start.
    displayFor := method(words,
        display := startDisplay
        words foreach(word, display = parse(word) apply(display))
        display
    )
)
