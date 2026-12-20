BetweenTest := UnitTest clone do(
    setUpMap := method(
        m := Map clone
        m atPut("A", Assignment with("A", Coordinate with(0, 10)))
        m atPut("B", Assignment with("B", Coordinate with(10, 20)))
        m
    )

    testResolveIsMidpoint := method(
        b := Between with("M", "A", "B")
        assertTrue(b resolve(setUpMap) equals(Coordinate with(5, 15)))
    )

    testResolveKeepsHalves := method(
        m := setUpMap
        m atPut("B", Assignment with("B", Coordinate with(1, 11)))
        b := Between with("M", "A", "B")
        assertTrue(b resolve(m) equals(Coordinate with(0.5, 10.5)))
    )

    testResolveRecursesThroughReferences := method(
        m := setUpMap
        m atPut("C", Offset with("C", Coordinate with(10, 0), "A"))
        m atPut("M1", Between with("M1", "A", "C"))
        b := Between with("M2", "M1", "B")
        assertTrue(b resolve(m) equals(Coordinate with(7.5, 15)))
    )

    testResolveMissingReferenceRaises := method(
        assertRaisesException(Between with("M", "A", "X") resolve(setUpMap))
    )
)
