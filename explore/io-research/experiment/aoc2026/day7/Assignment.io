// "A is at X,Y": absolute position.
Assignment := Object clone do(
    id := nil
    position := nil

    with := method(id, position,
        a := self clone
        a id := id
        a position := position
        a
    )

    dependencies := method(list())

    resolve := method(objects, position)

    asString := method("Assignment(" .. id .. " at " .. position asString .. ")")
)
