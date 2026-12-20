/*
Day 6
*/

DayN := AoC clone do(
    // Parses lines of the form "ID-A,B,C" into an undirected graph.
    parseGraph := method(lines,
        graph := Graph clone
        lines foreach(line,
            line = line asMutable strip
            if(line size == 0, continue)
            parts := line split("-")
            id := parts at(0) asMutable strip
            graph addNode(id)
            if(parts size > 1,
                parts at(1) split(",") foreach(other,
                    other = other asMutable strip
                    if(other size > 0, graph addEdge(id, other))
                )
            )
        )
        graph
    )

    // Lays a complete, square, orthogonal graph out as a Grid of node
    // IDs. Starts at a degree-2 corner, walks the top border, then fills each
    // row from the one above. The orientation is arbitrary (any of the grid's
    // 8 symmetries is valid). Raises if the graph is not such a grid.
    convertGraphToGrid := method(graph,
        count := graph nodeCount
        size := count sqrt round
        if(size * size != count, Exception raise("Not square: " .. count .. " nodes"))
        if(size == 1, return Grid with(list(graph nodes)))

        corner := graph nodes detect(id, graph neighbors(id) size == 2)
        if(corner isNil, Exception raise("No corner node found"))

        placed := Map clone
        place := method(id, placed atPut(id, true); id)
        unplaced := method(id, graph neighbors(id) select(n, placed hasKey(n) not))

        top := list(place(corner))
        while(top size < size,
            // The border neighbour has lower degree than the interior one.
            next := unplaced(top last) sortBy(block(a, b, graph neighbors(a) size < graph neighbors(b) size)) first
            if(next isNil, Exception raise("Broken top row"))
            top append(place(next))
        )

        grid := Grid with(list(top))
        for(r, 1, size - 1,
            above := grid row(grid height - 1)
            row := list()
            above foreach(c, up,
                candidates := unplaced(up)
                if(c > 0, candidates = candidates select(n, graph hasEdge(n, row last)))
                if(candidates size != 1, Exception raise("Ambiguous cell at row " .. r .. " column " .. c))
                row append(place(candidates first))
            )
            grid addRow(row)
        )

        verifyGrid(graph, grid)
        grid
    )

    // Every graph edge must join orthogonally adjacent cells, and the edge
    // count must match a full grid.
    verifyGrid := method(graph, grid,
        size := grid height
        if(graph edgeCount != 2 * size * (size - 1), Exception raise("Wrong edge count for a full grid"))
        pos := Map clone
        grid rows foreach(r, row, row foreach(c, id, pos atPut(id, list(r, c))))
        graph nodes foreach(id,
            graph neighbors(id) foreach(n,
                a := pos at(id)
                b := pos at(n)
                if(((a at(0) - b at(0)) abs + (a at(1) - b at(1)) abs) != 1,
                    Exception raise("Edge " .. id .. "-" .. n .. " is not between adjacent cells"))
            )
        )
    )

    // Builds a Coordinate from puzzle (x, y) notation.
    fromXY := method(x, y, Coordinate with(y, x))

    // Formats a Coordinate in puzzle (x,y) notation.
    xyString := method(c, "(" .. c column .. "," .. c row .. ")")

    exampleTargets := method(
        Map clone atPut("1", fromXY(11, 20)) atPut("2", fromXY(10, 22)) atPut("3", fromXY(12, 20))
    )

    realTargets := method(
        Map clone atPut("1", fromXY(47, 30)) atPut("2", fromXY(29, 59)) atPut("3", fromXY(56, 35))
    )

    // The 8 orientations of a square grid: {as-is, transposed} x {no flip,
    // vertical, horizontal, both}.
    orientations := method(grid,
        result := list()
        list(grid, grid transpose) foreach(base,
            result append(base)
            result append(base flipVertical)
            result append(base flipHorizontal)
            result append(base flipVertical flipHorizontal)
        )
        result
    )

    // Finds the orientation and shift that puts every target ID (a Map of
    // ID -> Coordinate) on its target. Returns a Map with "grid" and "shift"
    // (the shift is added to a grid coordinate to get its puzzle coordinate),
    // or nil if no orientation fits.
    alignGrid := method(grid, targets,
        anchorId := targets keys first
        orientations(grid) foreach(candidate,
            shift := targets at(anchorId) - candidate find(anchorId)
            misses := targets keys select(id, (candidate find(id) + shift) equals(targets at(id)) not)
            if(misses size == 0,
                return Map clone atPut("grid", candidate) atPut("shift", shift)
            )
        )
        nil
    )

    run := method(fileName,
        graph := parseGraph(loadFileLines(fileName))
        grid := convertGraphToGrid(graph)
        height := grid height
        width := grid width
        x := (width / 2) floor
        y := (height / 2) floor
        writeln("Width: ", width)
        writeln("Height: ", height)
        writeln("Center: ", grid at(y, x), " at (", x, ",", y, ")")

        // The example input is the 3x3 grid; anything larger is the real one.
        isExample := width == 3
        targets := if(isExample, exampleTargets, realTargets)
        lookupId := if(isExample, "7", "2026")

        aligned := alignGrid(grid, targets)
        if(aligned isNil, Exception raise("No orientation aligns lights 1, 2 and 3 with their targets"))
        shift := aligned at("shift")
        writeln("Shift (x,y): ", xyString(shift))
        writeln("Light ", lookupId, ": ", xyString(aligned at("grid") find(lookupId) + shift))
        grid
    )
)
