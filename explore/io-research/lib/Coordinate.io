// Zero-based position in a Grid.
Coordinate := Object clone do(
    row := 0
    column := 0

    with := method(r, c,
        co := self clone
        co row := r
        co column := c
        co
    )

    // Component-wise arithmetic; each returns a new Coordinate.
    setSlot("+", method(other, Coordinate with(row + other row, column + other column)))

    setSlot("-", method(other, Coordinate with(row - other row, column - other column)))

    setSlot("*", method(other, Coordinate with(row * other row, column * other column)))

    // Integer (floored) division; raises if either component of other is zero.
    setSlot("/", method(other,
        if(other row == 0 or other column == 0, Exception raise("Division by zero coordinate component"))
        Coordinate with((row / other row) floor, (column / other column) floor)
    ))

    equals := method(other, (row == other row) and (column == other column))

    asString := method("(" .. row .. "," .. column .. ")")
)
