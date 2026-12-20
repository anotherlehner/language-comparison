import java.io.File

enum class Direction {
    LEFT,
    RIGHT
}

data class Turn(val direction: Direction, val value: Int)

fun parseLine(line: String): Turn {
    if (line.length < 2) {
        throw IllegalArgumentException("Input line too short: $line")
    }

    val charCode = line[0]
    val numString = line.substring(1)

    val num = numString.toIntOrNull()
        ?: throw IllegalArgumentException("Could not parse number from line: $line")

    return when (charCode) {
        'L' -> Turn(Direction.LEFT, num)
        'R' -> Turn(Direction.RIGHT, num)
        else -> throw IllegalArgumentException(
            "Invalid direction code '$charCode'. Expected 'L' or 'R' in line: $line"
        )
    }
}

fun loadFile(filePath: String): List<Turn> {
    val file = File(filePath)
    return try {
        file.readLines()
            .mapNotNull { it.trim() }
            .filter { it.isNotEmpty() }
            .mapNotNull { line ->
                try {
                    parseLine(line)
                } catch (e: IllegalArgumentException) {
                    System.err.println("Parsing error: ${e.message}")
                    null
                }
            }
    } catch (e: Exception) {
        println("Error: File not found or read error at path: $filePath")
        emptyList()
    }
}

fun enterCombination(turns: List<Turn>) {
    var scale = 50
    var passedZero = 0

    for (turn in turns) {
        println("  Direction: ${turn.direction}, Value: ${turn.value}")

        scale = when (turn.direction) {
            Direction.LEFT -> {
                val newScale = scale - turn.value
                (newScale % 100 + 100) % 100
            }
            Direction.RIGHT -> {
                val newScale = scale + turn.value
                newScale % 100
            }
        }

        if (scale == 0) {
            passedZero++
        }
    }

    println(" Scale: $scale, passed zero: $passedZero times.")
}

fun main() {
    val inputFilePath = "input.txt"
    val resultList = loadFile(inputFilePath)

    if (resultList.isEmpty()) {
        println("The resulting list is empty.")
    } else {
        enterCombination(resultList)
    }
}
