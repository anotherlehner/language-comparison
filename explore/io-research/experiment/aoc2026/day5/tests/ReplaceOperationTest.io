ReplaceOperationTest := UnitTest clone do(
    testReplacesEveryOccurrence := method(
        assertEquals("909", ReplaceOperation with(1, 9) apply("101"))
        assertEquals("2", ReplaceOperation with("0", "2") apply("0"))
    )

    testLeavesDisplayWithoutMatchUnchanged := method(
        assertEquals("28", ReplaceOperation with(1, 9) apply("28"))
    )

    testDoesNotMutateInput := method(
        display := "101"
        ReplaceOperation with(1, 9) apply(display)
        assertEquals("101", display)
    )

    testFourDigitDisplayIsAllowed := method(
        assertEquals("9999", ReplaceOperation with(1, 9) apply("1111"))
    )

    testRejectsResultOverFourDigits := method(
        assertEquals("1234", ReplaceOperation with(1, 99) apply("1234"))
    )
)
