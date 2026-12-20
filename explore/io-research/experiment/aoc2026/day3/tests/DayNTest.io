DayNTest := UnitTest clone do(
    testPart2Input1 := method(
        DayN load("tests/p2_input1.txt")
        assertEquals(DayN getAllTreeSquares, 1)
    )

    testPart2Input2 := method(
        DayN load("tests/p2_input2.txt")
        assertEquals(DayN getAllTreeSquares, 6)
    )

    testPart2Input3 := method(
        DayN load("tests/p2_input3.txt")
        assertEquals(DayN getAllTreeSquares, 5)
    )

    testPart2Input4 := method(
        DayN load("tests/p2_input4.txt")
        assertEquals(DayN getAllTreeSquares, 196)
    )
)