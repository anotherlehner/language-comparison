PushDigitOperationTest := UnitTest clone do(
    testReplacesZero := method(
        assertEquals("9", PushDigitOperation with(9) apply("0"))
        assertEquals("7", PushDigitOperation with("7") apply("0"))
    )

    testAppendsToNonZero := method(
        assertEquals("19", PushDigitOperation with(9) apply("1"))
        assertEquals("995", PushDigitOperation with(5) apply("99"))
    )

    testAppendsZeroToNonZero := method(
        assertEquals("90", PushDigitOperation with(0) apply("9"))
    )

    testRejectsFifthDigit := method(
        assertEquals("9999", PushDigitOperation with(9) apply("9999"))
        assertEquals("1999", PushDigitOperation with(9) apply("199"))
    )
)
