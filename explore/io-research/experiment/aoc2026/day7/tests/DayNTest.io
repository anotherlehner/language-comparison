DayNTest := UnitTest clone do(
    testDependencyLinesIndentByDepth := method(
        m := Day7Parser parse("input-test.txt")
        lines := DayN dependencyLines("D", m)
        assertEquals("D: Between(D is between E and B)", lines at(0))
        assertEquals("  E: Assignment(E at (10379,13888))", lines at(1))
        assertEquals("  B: Offset(B is (17,-161) from A)", lines at(2))
        assertEquals("    A: Assignment(A at (10606,13707))", lines at(3))
        assertEquals(4, lines size)
    )

    testUnknownIdentifierIsReported := method(
        assertEquals(list("X: (unknown)"), DayN dependencyLines("X", Map clone))
    )

    testCycleStops := method(
        m := Map clone
        m atPut("A", Offset with("A", Coordinate with(1, 1), "B"))
        m atPut("B", Offset with("B", Coordinate with(1, 1), "A"))
        assertEquals("    A: (cycle)", DayN dependencyLines("A", m) last)
    )

    testUndefinedIds := method(
        m := Day7Parser parse("input-test.txt")
        assertEquals(list("H", "Q", "X"), DayN undefinedIds(m))
    )
)
