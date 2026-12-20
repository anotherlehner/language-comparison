DivideOperationTest := UnitTest clone do(
    testDividesByGivenNumber := method(
        assertEquals("5", DivideOperation with(2) apply("10"))
        assertEquals("3", DivideOperation with("3") apply("9"))
    )

    testRoundsDown := method(
        assertEquals("4", DivideOperation with(2) apply("9"))
        assertEquals("0", DivideOperation with(2) apply("1"))
    )

    testFourDigitDisplayIsAllowed := method(
        assertEquals("4999", DivideOperation with(2) apply("9999"))
    )
)
