// "A is +X,+Y from B": position relative to another identifier.
Offset := Object clone do(
    id := nil
    from := nil
    vector := nil

    with := method(id, vector, from,
        o := self clone
        o id := id
        o vector := vector
        o from := from
        o
    )

    dependencies := method(list(from))

    resolve := method(objects,
        origin := objects at(from)
        if(origin isNil, Exception raise("Unknown identifier: " .. from))
        origin resolve(objects) + vector
    )

    asString := method("Offset(" .. id .. " is " .. vector asString .. " from " .. from .. ")")
)
