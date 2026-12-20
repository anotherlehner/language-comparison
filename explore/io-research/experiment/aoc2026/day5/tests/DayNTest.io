DayNTest := UnitTest clone do(
    testCreateTree := method(
        root := DayN createTree("input-test.txt", 2)
        words := list("[9]", "[*9]", "[/2]", "[1->9]", "[oct]", "[bksp]")

        assertEquals("0", root value)
        levels := list(root)
        for(depth, 1, 2,
            next := list()
            levels foreach(node,
                assertEquals(6, node children size)
                node children foreach(i, child,
                    assertEquals(words at(i), child value)
                    next append(child)
                )
            )
            levels = next
        )
        assertEquals(36, levels size)
        levels foreach(leaf, assertEquals(0, leaf children size))
    )

    testLoadWordsSplitsFirstLine := method(
        assertEquals(list("[9]", "[*9]", "[/2]", "[1->9]", "[oct]", "[bksp]"), DayN loadWords("input-test.txt"))
    )

    testSumOfDistinctDisplaysForDepthTwoTree := method(
        counts := DayN countDisplays(DayN createTree("input-test.txt", 2))
        assertEquals(204, DayN sumOfDisplays(counts))
    )

    smallTree := method(
        root := Tree with("0")
        root addChild(Tree with("[9]")) addChild(Tree with("[9]"))
        root addChild(Tree with("[*9]"))
        root
    )

    testCountDisplaysRestartsEachCombinationFromZero := method(
        counts := DayN countDisplays(smallTree)

        assertEquals(2, counts at("0"))
        assertEquals(1, counts at("9"))
        assertEquals(1, counts at("99"))
        assertEquals(3, counts size)
    )

    testCountDisplaysReportsEachCombination := method(
        lines := list()
        DayN countDisplays(smallTree, block(label, display, lines append(label .. "=" .. display)))

        assertEquals(list("(no buttons pushed)=0", "[9]=9", "[9][9]=99", "[*9]=0"), lines)
    )

    testSortedDisplaysIsNumeric := method(
        counts := Map clone atPut("99", 1) atPut("9", 1) atPut("100", 1) atPut("0", 1)

        assertEquals(list("0", "9", "99", "100"), DayN sortedDisplays(counts))
    )

    testSumOfDisplaysCountsEachValueOnce := method(
        counts := Map clone atPut("99", 5) atPut("9", 7)

        assertEquals(108, DayN sumOfDisplays(counts))
    )

    // testReachableDisplaysFindsEveryStateOnce := method(
    //     reached := DayN reachableDisplays("input-test.txt")

    //     assertEquals(8040, reached size)
    //     assertTrue(reached hasKey("0"))
    //     assertTrue(reached hasKey("9999"))
    //     assertFalse(reached hasKey("10000"))
    // )

    // testSumOfReachableDisplays := method(
    //     assertEquals(35332647, DayN sumOfDisplays(DayN reachableDisplays("input-test.txt")))
    // )
)
