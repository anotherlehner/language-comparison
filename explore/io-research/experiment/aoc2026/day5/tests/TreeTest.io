TreeTest := UnitTest clone do(
    testChildrenAreIndependent := method(
        root := Tree with("root")
        first := root addChild(Tree with("first"))
        second := root addChild(Tree with("second"))
        first addChild(Tree with("leaf"))

        assertEquals(2, root children size)
        assertEquals("leaf", first children at(0) value)
        assertEquals(0, second children size)
    )

    testDepthFirstSearchVisitsPreOrderWithPaths := method(
        root := Tree with("root")
        first := root addChild(Tree with("first"))
        first addChild(Tree with("leaf"))
        root addChild(Tree with("second"))

        visited := list()
        count := root depthFirstSearch(block(node, path, visited append(path join("/"))))

        assertEquals(4, count)
        assertEquals(list("root", "root/first", "root/first/leaf", "root/second"), visited)
    )

    testDepthFirstSearchSingleNode := method(
        count := Tree with("only") depthFirstSearch(block(node, path, nil))
        assertEquals(1, count)
    )

    testStringShowsHierarchyInOrder := method(
        root := Tree with("root")
        root addChild(Tree with("first")) addChild(Tree with("leaf"))
        root addChild(Tree with("second"))

        assertEquals("root\n  first\n    leaf\n  second\n", root asString)
    )
)
