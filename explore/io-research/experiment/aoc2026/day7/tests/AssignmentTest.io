AssignmentTest := UnitTest clone do(
    testResolveReturnsPosition := method(
        a := Assignment with("A", Coordinate with(3, 4))
        assertTrue(a resolve(Map clone) equals(Coordinate with(3, 4)))
    )
)
