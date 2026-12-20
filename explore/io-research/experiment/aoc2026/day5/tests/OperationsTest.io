OperationsTest := UnitTest clone do(
    testParseBuildsConfiguredOperations := method(
        assertEquals("33", Operations parse("[3]") apply("3"))
        assertEquals("35", Operations parse("[*7]") apply("5"))
        assertEquals("4", Operations parse("[/3]") apply("14"))
        assertEquals("929", Operations parse("[1->9]") apply("121"))
        assertEquals("11", Operations parse("[oct]") apply("9"))
        assertEquals("1", Operations parse("[bksp]") apply("12"))
    )

    testParseRejectsUnknownWord := method(
        assertRaisesException(Operations parse("[wat]"))
    )

    testDisplayForFollowsPath := method(
        assertEquals("0", Operations displayFor(list()))
        assertEquals("891", Operations displayFor(list("[9]", "[9]", "[*9]")))
        assertEquals("36", Operations displayFor(list("[9]", "[/2]", "[*9]")))
    )
)
