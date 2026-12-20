AoCTest := UnitTest clone do(
    testLoadFileLines := method(
        lines := AoC loadFileLines("test.sh")
        assertEquals(5, lines size)
    )

    testLoadFileLinesRejectsMissingFile := method(
        assertRaisesException(AoC loadFileLines("missing"))
    )
)
