import java.io.IOException
import java.nio.file.Files
import java.nio.file.Paths
import scala.jdk.CollectionConverters.*
import scala.util.Using

object FileLister:
  def main(args: Array[String]): Unit =
    val currentPath = Paths.get(".").toAbsolutePath.normalize()
    println(s"--- Listing contents of: $currentPath ---")
    try
      Using.resource(Files.list(currentPath)) { entries =>
        entries.iterator().asScala
          .map(_.getFileName.toString)
          .toSeq
          .sorted
          .foreach(println)
      }
    catch
      case e: IOException =>
        println(s"An unexpected error occurred: ${e.getMessage}")
    println("----------------------------------------")