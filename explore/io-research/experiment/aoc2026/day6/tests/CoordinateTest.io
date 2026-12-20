CoordinateTest := UnitTest clone do(
    testWith := method(
        c := Coordinate with(2, 5)
        assertEquals(2, c row)
        assertEquals(5, c column)
    )

    testEquals := method(
        assertTrue(Coordinate with(1, 2) equals(Coordinate with(1, 2)))
        assertFalse(Coordinate with(1, 2) equals(Coordinate with(2, 1)))
    )

    testAdd := method(
        a := Coordinate with(1, 2)
        b := Coordinate with(3, 4)
        assertTrue((a + b) equals(Coordinate with(4, 6)))
        assertTrue(a equals(Coordinate with(1, 2)))
    )

    testSub := method(
        assertTrue((Coordinate with(5, 3) - Coordinate with(2, 4)) equals(Coordinate with(3, -1)))
    )

    testMul := method(
        assertTrue((Coordinate with(2, 3) * Coordinate with(4, -5)) equals(Coordinate with(8, -15)))
    )

    testDiv := method(
        assertTrue((Coordinate with(8, 9) / Coordinate with(2, 3)) equals(Coordinate with(4, 3)))
        assertTrue((Coordinate with(7, 7) / Coordinate with(2, 2)) equals(Coordinate with(3, 3)))
    )

    testDivByZeroRaises := method(
        assertRaisesException(Coordinate with(1, 1) / Coordinate with(0, 1))
    )

    testOperatorPrecedence := method(
        a := Coordinate with(1, 1)
        b := Coordinate with(2, 3)
        c := Coordinate with(4, 5)
        assertTrue((a + b * c) equals(Coordinate with(9, 16)))
    )

    testAsString := method(
        assertEquals("(3,4)", Coordinate with(3, 4) asString)
    )
)
