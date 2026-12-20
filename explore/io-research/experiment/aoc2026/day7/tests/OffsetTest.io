OffsetTest := UnitTest clone do(
    testResolveAddsVectorToFrom := method(
        m := Map clone
        m atPut("A", Assignment with("A", Coordinate with(10, 20)))
        o := Offset with("B", Coordinate with(-1, 5), "A")
        assertTrue(o resolve(m) equals(Coordinate with(9, 25)))
    )

    testResolveChains := method(
        m := Map clone
        m atPut("A", Assignment with("A", Coordinate with(10, 20)))
        m atPut("B", Offset with("B", Coordinate with(1, 1), "A"))
        o := Offset with("C", Coordinate with(2, -3), "B")
        assertTrue(o resolve(m) equals(Coordinate with(13, 18)))
    )

    testResolveMissingReferenceRaises := method(
        o := Offset with("B", Coordinate with(1, 1), "A")
        assertRaisesException(o resolve(Map clone))
    )
)
