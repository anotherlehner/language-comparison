/*
Day 5

Turn something like:

[9] [*9] [/2] [1->9] [oct] [bksp]

Into this:

0: (no buttons pushed)
1: [9][oct][bksp]
2: [9][/2][/2]
4: [9][/2]
5: [9][oct][/2]
8: [9][*9][bksp]
9: [9]
11: [9][oct]
13: [9][oct][oct]
36: [9][/2][*9]
40: [9][*9][/2]
49: [9][9][/2]
81: [9][*9]
89: [9][*9][1->9]
99: [9][9]
119: [9][oct][9]
121: [9][*9][oct]
143: [9][9][oct]
729: [9][*9][*9]
819: [9][*9][9]
891: [9][9][*9]
999: [9][9][9]

Sum the numbers:

4268
*/

DayN := AoC clone do(
    addLevels := method(node, words, remaining,
        if(remaining > 0,
            words foreach(word,
                child := node addChild(Tree with(word))
                addLevels(child, words, remaining - 1)
            )
        )
    )

    // The words are the whitespace-separated buttons on the first line of the file.
    loadWords := method(fileName,
        loadFileLines(fileName) at(0) splitNoEmpties(" ", "\t")
    )

    createTree := method(fileName, depth,
        root := Tree with("0")
        words := loadWords(fileName)
        // By default one layer per word: every combination of up to N presses of N buttons.
        addLevels(root, words, if(depth, depth, words size))
        root
    )

    // Walks the tree depth first. Every combination starts from a fresh display.
    // Returns a Map of resulting display value -> number of combinations that
    // produced it; onCombination(label, display) is called for each one.
    countDisplays := method(tree, onCombination,
        counts := Map clone
        tree depthFirstSearch(block(node, path,
            buttons := path slice(1)
            display := Operations displayFor(buttons)
            counts atPut(display, counts at(display, 0) + 1)
            if(onCombination, onCombination call(if(buttons isEmpty, "(no buttons pushed)", buttons join), display))
        ))
        counts
    )

    // Display values in ascending numeric order.
    sortedDisplays := method(counts,
        counts keys sortBy(block(a, b, a asNumber < b asNumber))
    )

    // Sum of each distinct display value (frequency is not a multiplier).
    sumOfDisplays := method(counts,
        counts keys map(asNumber) sum
    )

    // Depth-first search over display states rather than button sequences: each
    // distinct display is expanded once, so this finishes even though the
    // equivalent tree would be astronomically deep. Returns a Map whose keys are
    // every display reachable from "0".
    reachableDisplays := method(fileName,
        operations := loadWords(fileName) map(word, Operations parse(word))
        reached := Map clone atPut(Operations startDisplay, true)
        pending := list(Operations startDisplay)
        while(pending isEmpty not,
            display := pending pop
            operations foreach(operation,
                next := operation apply(display)
                if(reached hasKey(next) not,
                    reached atPut(next, true)
                    pending push(next)
                )
            )
        )
        reached
    )

    printReachableSum := method(fileName,
        writeln("Sum: ", sumOfDisplays(reachableDisplays(fileName)))
    )

    // Superseded by printReachableSum; prints the tree combination frequencies.
    // printCombinations := method(fileName,
    //     counts := countDisplays(createTree(fileName), nil)
    //     // block(label, display, writeln(label, " -> ", display))
    //     writeln("Total combinations: ", counts values sum)
    //     writeln("Display frequencies:")
    //     sortedDisplays(counts) foreach(display,
    //         writeln(display, ": ", counts at(display))
    //     )
    //     writeln("Sum: ", sumOfDisplays(counts))
    // )
)
