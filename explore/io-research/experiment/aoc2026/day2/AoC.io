// AoC utility parent object for providing common methods and constants
// Right now this isn't very useful since only file loading is included but it
// will hopefully grow as I do later puzzles.

AoC := Object clone do(
    loadFileLines := method(fileName, File with(fileName) readLines)
)
