import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class FileLister {

    public static void main(String[] args) {
        Path currentDir = Path.of(".");
        String dirPath = currentDir.toAbsolutePath().normalize().toString();

        System.out.println("--- Contents of Current Directory (" + dirPath + "): ---");

        try (var entries = Files.list(currentDir)) {
            entries.sorted()
                .map(Path::getFileName)
                .forEach(System.out::println);
        } catch (IOException e) {
            System.err.println("ERROR: Could not list directory contents.");
            System.err.println(e.getMessage());
        } finally {
            System.out.println("------------------------------------");
        }
    }
}
