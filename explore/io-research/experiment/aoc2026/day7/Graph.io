// Undirected graph. Node IDs are stored as strings; each node maps to the
// list of IDs it is connected to.
Graph := Object clone do(
    init := method(
        self adjacency := Map clone
    )

    addNode := method(id,
        key := id asString
        if(adjacency hasKey(key) not, adjacency atPut(key, list()))
        self
    )

    hasNode := method(id, adjacency hasKey(id asString))

    // Connections are not directional; duplicates are ignored.
    addEdge := method(a, b,
        addNode(a)
        addNode(b)
        ka := a asString
        kb := b asString
        if(adjacency at(ka) contains(kb) not, adjacency at(ka) append(kb))
        if(adjacency at(kb) contains(ka) not, adjacency at(kb) append(ka))
        self
    )

    hasEdge := method(a, b,
        if(hasNode(a) not, return false)
        adjacency at(a asString) contains(b asString)
    )

    neighbors := method(id,
        if(hasNode(id) not, return list())
        adjacency at(id asString) clone
    )

    nodes := method(adjacency keys sortInPlace)

    nodeCount := method(adjacency size)

    edgeCount := method(
        total := 0
        adjacency foreach(k, v, total = total + v size)
        (total / 2) floor
    )

    asString := method(
        result := ""
        nodes foreach(id,
            result = result .. id .. ": " .. (neighbors(id) sort join(", ")) .. "\n"
        )
        result
    )
)
