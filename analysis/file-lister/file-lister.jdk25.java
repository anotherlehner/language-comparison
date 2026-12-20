import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import static java.lang.System.err;
import static java.lang.System.out.println;

void main() {
    var currentDir = Path.of(".");
    var dirPath = currentDir.toAbsolutePath().normalize().toString();

    println(STR."--- Contents of Current Directory (\{dirPath}): ---");

    try (var entries = Files.list(currentDir)) {
        entries.map(Path::getFileName)
            .sorted()
            .forEach(path -> println(STR."    \{path}"));
    } catch (IOException e) {
        err.println("ERROR: Could not list directory contents: " + e.getMessage());
    }
}