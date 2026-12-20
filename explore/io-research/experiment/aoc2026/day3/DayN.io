/*
Day 3

.#..#
.....
.....
.#..#
.....

The idea is to find the number of exact squares formed by trees at their four corners.

I wonder if I can do this by loading the file into a 2d array and then looping through
it a row at a time and for each tree find any squares that it's a member of? I would
only need to do this "forward" because it would include any in the backward direction.
It would get all squares that the tree is a part of below in following rows so there
would be no reason to look back up. 
*/

DayN := AoC clone do(
    TREE := "#"

    load := method(fileName,
        self grid := loadFileLines(fileName)
        self height := grid size
        self width := grid at(0) size
    )

    isTree := method(x, y,
        if (x < 0 or(y < 0) or(x > width-1) or(y > height-1), return false)
        ch := grid at(y) at(x)
        if (ch,
            ch asCharacter == TREE,
            false
        )
    )

    coord := method(x, y,
        "(x:" .. x .. "," .. "y:" .. y .. ")"
    )

    getTreeSquares := method(x, y,
        if(isTree(x, y),
            // From each tree step outward in both x and y by 1 each iteration
            // on each iteration check four corners for trees
            // if each corner has a tree then increment squares
            // trick is to expand outward as a square, equal x and y lengths
            nTreeSquares := 0
            for(ti, 1, grid size - 1, 1,
                if(isTree(x,y) and(isTree(x+ti, y)) and(isTree(x+ti,y+ti)) and(isTree(x,y+ti)),
                    nTreeSquares = nTreeSquares + 1
                )
                // TODO: WHY IS THERE AN OFF-BY-ONE ERROR HERE ON ti ??? (vs ti - 1)
                // Imagine rotating a square of trees forward from the the given starting point x,y
                // and we calculate whether each imaginary rotated square matches one that exists
                // the trick is we need to generate potential rotated trees to obtain all the possible
                // coordinate pairs
                for(ri, 1, ti - 1, 1,
                    if(isTree(x,y) and(isTree(x+ri-ti, y+ri)) and(isTree(x+ri+ri-ti,y+ti)) and(isTree(x+ri,y+ti-ri)),
                        nTreeSquares = nTreeSquares + 1 // we may be part of multiple rotated squares?
                    )
                )
            )
            nTreeSquares
        ,
            0
        )
    )

    getAllTreeSquares := method(
        // For each tree in the grid call a method to compute the number of
        // "sub-trees" that exist where the found tree is the top left corner
        // of the square, and sum them
        nTreeSquares := 0
        grid foreach(ri, row,
            row foreach(ci, ch,
                nTreeSquares = nTreeSquares + getTreeSquares(ci, ri)
            )
        )
        nTreeSquares
    )

    part1 := method(
        writeln("nTreeSquares: ", getAllTreeSquares)
    )
)
