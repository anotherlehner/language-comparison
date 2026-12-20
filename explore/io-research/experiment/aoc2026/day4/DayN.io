/*
Day 4

Find the minimum number of instructions to reproduce each ordered line. 
The chars in a line can be from "roygbv" (in that order).

Ex1: rgbrgbrgbr

The shortest instruction for this example is `rgb`, it will reproduce
the line by repetition, the end doesn't matter that it's cut off.

Lines can have missing values like this:

Ex2: o??v???y

We must select the minimum number of symbols required to reproduce this
line via automatic repetition. Here one option is `ovyvo`.
(this seems like the hardest part of the puzzle)

Ex3: ?????

If a line is all question marks then any symbol can be used, eg "r".

Ex4: ??b????

If a line contains only a single symbol then that single symbol can be
used as the minimum, "b" in this case

Ex5: whole file input should have mins added together
```
rgbrgbrgbr
o??v???y
?????
```

The solution to this would be: 3 + 5 + 1 = 9
*/

DayN := AoC clone do(
    findSub := method(barCode, length,
        slots := List clone setSize(length) map(x, "")

        barCode foreach(i, ch,
            char := ch asCharacter
            if(char == "?", continue)

            pos := i % length
            current := slots at(pos)

            if(current == "",
                slots atPut(pos, char),
                if(current != char, return nil)
            )
        )

        slots map(c, if(c == "", "r", c)) join
    )

    findInstructionsForBarCode := method(barCode,
        for(length, 1, barCode size,
            res := findSub(barCode, length)
            if(res != nil, return res)
        )
        nil
    )

    part1 := method(fileName,
        total := loadFileLines(fileName) reduce(acc, line,
            acc + findInstructionsForBarCode(line) size
        , 0)
        writeln("Part 1: ", total)
    )
)
