// UnitTest discovers methods whose names begin with "test".
Day1Test := UnitTest clone do(
    // Day1 stores its counts in a mutable Map. Give every test a fresh map
    // so the order in which the test runner executes tests does not matter.
    setUp := method(
        Day1 counts = Map clone
    )

    testLoadCountsEachLine := method(
        Day1 load("input-test.txt")
        assertEquals(6, Day1 counts size)
        assertEquals(6, Day1 counts at("57"))
        assertEquals(5, Day1 counts at("43"))
        assertEquals(4, Day1 counts at("76"))
        assertEquals(3, Day1 counts at("78"))
        assertEquals(2, Day1 counts at("45"))
        assertEquals(1, Day1 counts at("55"))
    )

    testLoadAccumulatesAcrossCalls := method(
        Day1 load("input-test.txt")
        Day1 load("input-test.txt")
        assertEquals(6, Day1 counts size)
        assertEquals(12, Day1 counts at("57"))
        assertEquals(2, Day1 counts at("55"))
    )

    testTopAndBottomThree := method(
        // Distinct frequencies make both the order and cutoff unambiguous.
        Day1 counts atPut("10", 2) atPut("20", 4) atPut("30", 1) atPut("40", 3)
        assertEquals(list(list("20", 4), list("40", 3), list("10", 2)), Day1 topThree)
        assertEquals(list(list("30", 1), list("10", 2), list("40", 3)), Day1 bottomThree)
    )

    testTiedFrequencies := method(
        // A tie has no guaranteed key order. All three entries must still
        // appear, and their counts must be preserved.
        Day1 counts atPut("10", 2) atPut("20", 2) atPut("30", 2)
        list(Day1 topThree, Day1 bottomThree) foreach(result,
            assertEquals(3, result size)
            assertTrue(result contains(list("10", 2)))
            assertTrue(result contains(list("20", 2)))
            assertTrue(result contains(list("30", 2)))
        )
    )

    testFewerThanThreeEntries := method(
        assertEquals(0, Day1 topThree size)
        assertEquals(0, Day1 bottomThree size)
        Day1 counts atPut("10", 1) atPut("20", 2)
        assertEquals(list(list("20", 2), list("10", 1)), Day1 topThree)
        assertEquals(list(list("10", 1), list("20", 2)), Day1 bottomThree)
        // The puzzle methods require three distinct entries.
        assertRaisesException(Day1 part1)
        assertRaisesException(Day1 part2)
    )

    testPuzzleAnswersForExample := method(
        Day1 load("input-test.txt")
        assertEquals(186276, Day1 part1)
        assertEquals(193050, Day1 part2)
    )
)