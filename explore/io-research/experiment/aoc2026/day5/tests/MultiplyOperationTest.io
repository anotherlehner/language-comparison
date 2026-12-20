MultiplyOperationTest := UnitTest clone do(
    testMultipliesByGivenNumber := method(
        assertEquals("81", MultiplyOperation with(9) apply("9"))
        assertEquals("35", MultiplyOperation with("7") apply("5"))
    )

    testZeroStaysZero := method(
        assertEquals("0", MultiplyOperation with(9) apply("0"))
    )

    testRejectsResultOverFourDigits := method(
        assertEquals("1200", MultiplyOperation with(9) apply("1200"))
        assertEquals("9990", MultiplyOperation with(10) apply("999"))
    )
)
