Tree := Object clone do(
    init := method(
        self children := list()
    )

    with := method(value,
        node := self clone
        node value := value
        node
    )

    addChild := method(child,
        children append(child)
        child
    )

    // Pre-order depth-first search. Calls visitor(node, path) for every node,
    // where path is the list of values from the root to the node (inclusive).
    // Returns the number of nodes visited.
    depthFirstSearch := method(visitor,
        dfsVisit(visitor, list())
    )

    dfsVisit := method(visitor, parentPath,
        path := parentPath clone append(value)
        visitor call(self, path)
        count := 1
        children foreach(child,
            count = count + child dfsVisit(visitor, path)
        )
        count
    )

    asIndentedString := method(indent,
        result := indent .. value .. "\n"
        children foreach(child,
            result = result .. child asIndentedString(indent .. "  ")
        )
        result
    )

    asString := method(asIndentedString(""))
)
