// "A is between B and C": halfway between two other identifiers.
Between := Object clone do(
    id := nil
    first := nil
    second := nil

    with := method(id, first, second,
        b := self clone
        b id := id
        b first := first
        b second := second
        b
    )

    dependencies := method(list(first, second))

    // Exact midpoint; components may be fractional.
    resolve := method(objects,
        a := resolveId(first, objects)
        b := resolveId(second, objects)
        Coordinate with((a row + b row) / 2, (a column + b column) / 2)
    )

    resolveId := method(name, objects,
        obj := objects at(name)
        if(obj isNil, Exception raise("Unknown identifier: " .. name))
        obj resolve(objects)
    )

    asString := method("Between(" .. id .. " is between " .. first .. " and " .. second .. ")")
)
