// UnitTest discovers methods whose names begin with "test".
AoCTest := UnitTest clone do(
    testLoadFileLines := method(
        // Check the line count and boundaries of the shared sample file.
        lines := AoC loadFileLines("input-test.txt")
        assertEquals(21, lines size)
        assertEquals("57", lines first)
        assertEquals("76", lines last)
    )

    testLoadFileLinesRejectsMissingFile := method(
        // input-test.txt is a file, so a child path beneath it cannot exist.
        assertRaisesException(AoC loadFileLines("input-test.txt/missing"))
    )
)
