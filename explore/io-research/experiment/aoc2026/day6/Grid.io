// Two-dimensional matrix of values stored as a list of rows. Coordinates are
// (row, column), zero-based.
Grid := Object clone do(
    init := method(
        self rows := list()
    )

    with := method(rowList,
        g := self clone
        rowList foreach(r, g addRow(r))
        g
    )

    withSize := method(height, width, fill,
        g := self clone
        height repeat(g addRow(list() setSize(width) mapInPlace(v, fill)))
        g
    )

    // Rows are copied so the grid never shares storage with the caller.
    addRow := method(row, rows append(row clone); self)

    row := method(r, rows at(r))

    height := method(rows size)

    width := method(if(rows size == 0, 0, rows first size))

    at := method(r, c, rows at(r) at(c))

    atPut := method(r, c, value, rows at(r) atPut(c, value); self)

    // Returns the Coordinate of the first cell equal to value, or nil.
    find := method(value,
        rows foreach(r, row,
            c := row indexOf(value)
            if(c, return Coordinate with(r, c))
        )
        nil
    )

    values := method(rows flatten)

    // T[j, i] = M[i, j]
    transpose := method(
        t := Grid withSize(width, height, nil)
        height repeat(i,
            width repeat(j,
                t atPut(j, i, at(i, j))
            )
        )
        t
    )

    // Mirror left to right (each row reversed). Returns a new grid.
    flipHorizontal := method(
        Grid with(rows map(r, r reverse))
    )

    // Mirror top to bottom (row order reversed). Returns a new grid.
    flipVertical := method(
        Grid with(rows reverse)
    )

    equals := method(other, rows == other rows)

    asString := method(
        rows map(r, r join(" ")) join("\n") .. "\n"
    )
)
