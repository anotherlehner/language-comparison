GraphTest := UnitTest clone do(
    testAddNode := method(
        g := Graph clone addNode(1)
        assertTrue(g hasNode(1))
        assertTrue(g hasNode("1"))
        assertFalse(g hasNode(2))
        assertEquals(1, g nodeCount)
    )

    testAddEdgeIsUndirectedAndCreatesNodes := method(
        g := Graph clone addEdge(1, 2)
        assertTrue(g hasEdge(1, 2))
        assertTrue(g hasEdge(2, 1))
        assertEquals(2, g nodeCount)
        assertEquals(1, g edgeCount)
    )

    testDuplicateEdgesIgnored := method(
        g := Graph clone addEdge(1, 2) addEdge(2, 1) addEdge(1, 2)
        assertEquals(1, g edgeCount)
        assertEquals(list("2"), g neighbors(1))
    )

    testInstancesAreIndependent := method(
        a := Graph clone addEdge(1, 2)
        b := Graph clone
        assertEquals(0, b nodeCount)
        assertFalse(b hasEdge(1, 2))
    )

    testNeighborsOfUnknownNodeIsEmpty := method(
        assertEquals(0, Graph clone neighbors(9) size)
    )

    testAsStringIsSorted := method(
        g := Graph clone addEdge(5, 7) addEdge(5, 6)
        assertEquals("5: 6, 7\n6: 5\n7: 5\n", g asString)
    )
)
