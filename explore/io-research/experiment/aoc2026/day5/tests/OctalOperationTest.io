OctalOperationTest := UnitTest clone do(
    testConvertsToOctal := method(
        assertEquals("11", OctalOperation apply("9"))
        assertEquals("1747", OctalOperation apply("999"))
    )

    testZeroStaysZero := method(
        assertEquals("0", OctalOperation apply("0"))
    )

    testRejectsResultOverFourDigits := method(
        assertEquals("9999", OctalOperation apply("9999"))
        assertEquals("1747", OctalOperation apply("999"))
    )
)
