import kotlin.io.path.*

fun main() {
    val currentPath = Path(".").toAbsolutePath().normalize()

    println("--- Listing contents of: $currentPath ---")

    try {
        currentPath.listDirectoryEntries()
            .sorted()
            .forEach { println(it.name) }
    } catch (e: Exception) {
        System.err.println("ERROR: Could not read directory: ${e.message}")
    }

    println("----------------------------------------------------------------")
}