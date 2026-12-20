GridTest := UnitTest clone do(
    sample := method(Grid with(list(list(1, 2, 3), list(4, 5, 6))))

    testDimensions := method(
        g := sample
        assertEquals(2, g height)
        assertEquals(3, g width)
        assertEquals(0, Grid clone height)
        assertEquals(0, Grid clone width)
    )

    testAtAndAtPut := method(
        g := sample
        assertEquals(6, g at(1, 2))
        g atPut(0, 1, 9)
        assertEquals(9, g at(0, 1))
    )

    testWithCopiesRows := method(
        source := list(1, 2)
        g := Grid with(list(source))
        g atPut(0, 0, 7)
        assertEquals(1, source at(0))
    )

    testInstancesAreIndependent := method(
        a := Grid clone addRow(list(1))
        assertEquals(0, Grid clone height)
    )

    testWithSizeFillsAndRowsAreDistinct := method(
        g := Grid withSize(2, 3, 0)
        g atPut(0, 0, 5)
        assertEquals(2, g height)
        assertEquals(3, g width)
        assertEquals(5, g at(0, 0))
        assertEquals(0, g at(1, 0))
    )

    testFind := method(
        g := sample
        found := g find(4)
        assertEquals(1, found row)
        assertEquals(0, found column)
        assertEquals(nil, g find(99))
    )

    testValues := method(
        assertEquals(list(1, 2, 3, 4, 5, 6), sample values)
    )

    testTranspose := method(
        t := sample transpose
        assertEquals(3, t height)
        assertEquals(2, t width)
        assertEquals(list(list(1, 4), list(2, 5), list(3, 6)), t rows)
        assertEquals(sample at(1, 2), t at(2, 1))
    )

    testTransposeTwiceIsIdentity := method(
        assertTrue(sample transpose transpose equals(sample))
    )

    testTransposeDoesNotModifyOriginal := method(
        g := sample
        g transpose
        assertEquals(list(list(1, 2, 3), list(4, 5, 6)), g rows)
    )

    testFlipHorizontal := method(
        g := sample
        assertEquals(list(list(3, 2, 1), list(6, 5, 4)), g flipHorizontal rows)
        assertEquals(list(list(1, 2, 3), list(4, 5, 6)), g rows)
    )

    testFlipVertical := method(
        g := sample
        assertEquals(list(list(4, 5, 6), list(1, 2, 3)), g flipVertical rows)
        assertEquals(list(list(1, 2, 3), list(4, 5, 6)), g rows)
    )

    testFlipTwiceIsIdentity := method(
        assertTrue(sample flipHorizontal flipHorizontal equals(sample))
        assertTrue(sample flipVertical flipVertical equals(sample))
    )

    testAsString := method(
        assertEquals("1 2 3\n4 5 6\n", sample asString)
    )
)
