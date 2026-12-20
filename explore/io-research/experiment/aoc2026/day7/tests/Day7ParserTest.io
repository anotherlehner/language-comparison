Day7ParserTest := UnitTest clone do(
    testParseCoordinate := method(
        assertTrue(Day7Parser parseCoordinate("-3,+4") equals(Coordinate with(-3, 4)))
    )

    testParseAssignment := method(
        a := Day7Parser parseLine("A is at 10606,13707")
        assertEquals("A", a id)
        assertTrue(a position equals(Coordinate with(10606, 13707)))
    )

    testParseOffset := method(
        o := Day7Parser parseLine("B is +17,-161 from A")
        assertEquals("B", o id)
        assertEquals("A", o from)
        assertTrue(o vector equals(Coordinate with(17, -161)))
    )

    testParseBetween := method(
        b := Day7Parser parseLine("S is between F and C")
        assertEquals("F", b first)
        assertEquals("C", b second)
    )

    testBadLinesRaise := method(
        assertRaisesException(Day7Parser parseLine("A is somewhere"))
        assertRaisesException(Day7Parser parseLine("A is at 1"))
        assertRaisesException(Day7Parser parseLine("A is +x,1 from B"))
    )

    testParseFile := method(
        m := Day7Parser parse("input-test.txt")
        assertEquals(13, m size)
        assertEquals("Assignment", m at("A") type)
        assertEquals("Offset", m at("C") type)
        assertEquals("Between", m at("SHOVEL") type)
        assertEquals("Between(D is between E and B)", m at("D") asString)
    )
)
