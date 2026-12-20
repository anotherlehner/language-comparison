BackspaceOperationTest := UnitTest clone do(
    testRemovesRightmostDigit := method(
        assertEquals("12", BackspaceOperation apply("123"))
    )

    testSingleDigitBecomesZero := method(
        assertEquals("0", BackspaceOperation apply("7"))
        assertEquals("0", BackspaceOperation apply("0"))
    )

    testFourDigitDisplayIsAllowed := method(
        assertEquals("999", BackspaceOperation apply("9999"))
    )
)
