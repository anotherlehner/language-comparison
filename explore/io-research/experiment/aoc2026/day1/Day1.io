Day1 := AoC clone do(
    counts := Map clone

    load := method(fileName,
        loadFileLines(fileName) foreach(line,
            counts atPut(line, (counts at(line) ifNilEval(0)) + 1)
        )
    )

    sortedCountsList := method(sortByBlock,
        counts asList sortBy(sortByBlock) exSlice(0, 3)
    )

    topThree := method(
        sortedCountsList(block(a, b, a at(1) > b at(1)))
    )

    bottomThree := method(
        sortedCountsList(block(a, b, a at(1) < b at(1)))
    )

    part1 := method(
        topthree := Day1 topThree
        topthree at(0) at(0) asNumber * 
            topthree at(1) at(0) asNumber * 
            topthree at(2) at(0) asNumber
    )

    part2 := method(
        bottomthree := Day1 bottomThree
        bottomthree at(0) at(0) asNumber * 
            bottomthree at(1) at(0) asNumber * 
            bottomthree at(2) at(0) asNumber
    )
)
