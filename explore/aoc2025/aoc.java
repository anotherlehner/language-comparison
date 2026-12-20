import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Collections;
import java.util.List;

enum Direction { LEFT, RIGHT }
record Turn(Direction direction, int value) { }

public class CombinationLock {
    static Turn parseLine(String line) {
        if (line.length() < 2) {
            throw new IllegalArgumentException("Input line too short: " + line);
        }
        final var charCode = line.charAt(0);
        final var numString = line.substring(1);
        final int num;
        try {
            num = Integer.parseInt(numString);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Could not parse number from line: " + line);
        }
        return switch (charCode) {
            case 'L' -> new Turn(Direction.LEFT, num);
            case 'R' -> new Turn(Direction.RIGHT, num);
            default -> throw new IllegalArgumentException(
                    "Invalid direction code '" + charCode + "'. Expected 'L' or 'R' in line: " + line);
        };
    }

    static List<Turn> loadFile(String filePath) {
        final var path = Path.of(filePath);
        try {
            final var lines = Files.readAllLines(path);
            return lines.stream()
                    .filter(l -> !l.trim().isEmpty())
                    .map(line -> {
                        try {
                            return parseLine(line);
                        } catch (IllegalArgumentException e) {
                            System.err.println("Parsing error: " + e.getMessage());
                            return null; 
                        }
                    })
                    .filter(java.util.Objects::nonNull) 
                    .toList(); 
        } catch (IOException e) {
            System.out.println("Error: File not found or read error at path: " + filePath);
            return Collections.emptyList();
        }
    }

    static void enterCombination(List<Turn> turns) {
        var scale = 50;
        var passedZero = 0;
        for (final var turn : turns) {
            System.out.printf("  Direction: %s, Value: %d%n", turn.direction(), turn.value());
            scale = switch (turn.direction()) {
                case LEFT -> {
                    yield ((scale - turn.value()) % 100 + 100) % 100;
                }
                case RIGHT -> {
                    yield (scale + turn.value()) % 100;
                }
            };
            if (scale == 0) {
                passedZero++;
            }
        }
        System.out.printf(" Scale: %d, passed zero: %d times.%n", scale, passedZero);
    }

    public static void main(String[] args) {
        final var inputFilePath = "input.txt";
        final var resultList = loadFile(inputFilePath);
        if (resultList.isEmpty()) {
            System.out.println("The resulting list is empty.");
        } else {
            enterCombination(resultList);
        }
    }
}