/*
Day 7
*/

DayN := AoC clone do(
    run := method(fileName,
        objects := Day7Parser parse(fileName)
        objects keys sort foreach(k,
            // Bind first: chaining "objects at(k) asString" inside writeln misdispatches under this Io build.
            obj := objects at(k)
            // writeln(k, ": ", obj asString)
        )
        // shovel := objects at("SHOVEL")
        // if(shovel isNil, Exception raise("No SHOVEL in " .. fileName))
        // writeln("SHOVEL resolves to ", shovel resolve(objects) asString)

        // printDependencies("T", objects)
        findUndefined(objects)

        // D and X do not have coordinate definitions
        // writeln("D resolves to ", objects at("D") resolve(objects) asString)
        // writeln("GDKSGJ resolves to ", objects at("GDKSGJ") resolve(objects) asString)
    )

    // Lines for id and everything needed to resolve it, indented by depth.
    // Does not resolve anything; ids already on the current path are marked
    // as cycles instead of being followed.
    dependencyLines := method(id, objects, depth, path,
        if(depth == nil, depth = 0)
        if(path == nil, path = list())
        indent := "  " repeated(depth)
        obj := objects at(id)
        if(obj isNil, return list(indent .. id .. ": (unknown)"))
        if(path contains(id), return list(indent .. id .. ": (cycle)"))
        lines := list(indent .. id .. ": " .. obj asString)
        path append(id)
        obj dependencies foreach(dep,
            lines appendSeq(dependencyLines(dep, objects, depth + 1, path))
        )
        path pop
        lines
    )

    printDependencies := method(id, objects,
        dependencyLines(id, objects) foreach(l, writeln(l))
    )

    // Sorted, de-duplicated identifiers referenced by some object but not defined.
    undefinedIds := method(objects,
        missing := list()
        objects keys foreach(k,
            obj := objects at(k)
            obj dependencies foreach(dep,
                if(objects hasKey(dep), continue)
                if(missing contains(dep), continue)
                missing append(dep)
            )
        )
        missing sort
    )

    findUndefined := method(objects,
        undefinedIds(objects) foreach(id, writeln("Undefined: ", id))
    )
)
