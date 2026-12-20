import java.nio.file.Paths

def listDirectoryContents() {
    def currentDir = Paths.get(".").toAbsolutePath().normalize().toFile()
    println "--- Listing contents of: ${currentDir} ---"
    try {
        currentDir.list().sort().each { fileName ->
            println fileName
        }
    } catch (SecurityException e) {
        println "ERROR: Permission denied. Cannot read directory."
    } catch (Exception e) {
        println "An unexpected error occurred: ${e.message}"
    }
    println "------------------------------------"
}

listDirectoryContents()