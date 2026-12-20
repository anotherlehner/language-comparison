DayNTest := UnitTest clone do(
    testParseGraph := method(
        g := DayN parseGraph(list("7-8", "6-9,8", "5-7,6,2", ""))
        assertEquals(6, g nodeCount)
        assertTrue(g hasEdge(7, 8))
        assertTrue(g hasEdge(8, 6))
        assertEquals(list("2", "6", "7"), g neighbors(5) sort)
        assertEquals(6, g edgeCount)
    )

    testConvertGraphToGrid := method(
        grid := DayN convertGraphToGrid(DayN parseGraph(AoC loadFileLines("input-test.txt")))
        assertEquals(3, grid height)
        assertEquals(3, grid width)
        assertEquals("6", grid at(1, 1))
        assertEquals(9, grid values size)
    )

    testConvertRejectsNonSquare := method(
        assertRaisesException(DayN convertGraphToGrid(DayN parseGraph(list("1-2", "2-3"))))
    )

    testConvertRejectsBrokenGrid := method(
        assertRaisesException(DayN convertGraphToGrid(DayN parseGraph(list("1-2", "2-3", "3-4"))))
    )

    testOrientationsAreEightDistinctGrids := method(
        grid := DayN convertGraphToGrid(DayN parseGraph(AoC loadFileLines("input-test.txt")))
        all := DayN orientations(grid)
        assertEquals(8, all size)
        assertEquals(8, all map(g, g asString) unique size)
    )

    testAlignGridExample := method(
        grid := DayN convertGraphToGrid(DayN parseGraph(AoC loadFileLines("input-test.txt")))
        aligned := DayN alignGrid(grid, DayN exampleTargets)
        pos := aligned at("grid") find("7") + aligned at("shift")
        assertEquals("(12,22)", DayN xyString(pos))
    )

    testAlignGridReturnsNilWhenImpossible := method(
        grid := DayN convertGraphToGrid(DayN parseGraph(AoC loadFileLines("input-test.txt")))
        targets := Map clone atPut("1", DayN fromXY(0, 0)) atPut("2", DayN fromXY(5, 5))
        assertEquals(nil, DayN alignGrid(grid, targets))
    )

    testRunReturnsGrid := method(
        grid := DayN run("input-test.txt")
        assertEquals("6", grid at(1, 1))
    )
)
