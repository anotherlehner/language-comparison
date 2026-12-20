DayNTest := UnitTest clone do(
    testPart1Input1 := method(
        assertEquals(DayN findInstructionsForBarCode("rgbrgbrgbr"), "rgb")
    )

    testPart1Input2 := method(
        // TODO: CHECK MINIMUM LENGTH INSTEAD OF EXPLICIT CODE?
        // assertEquals(DayN findInstructionsForBarCode("o??v???y"), "ovyvo")
        assertEquals(DayN findInstructionsForBarCode("o??v???y") size, 5)
    )

    testPart1Input3 := method(
        assertEquals(DayN findInstructionsForBarCode("?????") size, 1)
    )

    testPart1Input4 := method(
        assertEquals(DayN findInstructionsForBarCode("??bg?v??") size, 4)
    )

    testPart1Input5 := method(
        result := DayN findInstructionsForBarCode("??b?????")
        assertEquals(result size, 1)
        assertEquals(result, "b")
    )

    testPart1Input6 := method(
        assertEquals(DayN findInstructionsForBarCode("?rv") size, 2)
    )
)