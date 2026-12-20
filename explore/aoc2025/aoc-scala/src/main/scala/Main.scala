import scala.io.Source
import scala.util.control.NonFatal

object FileProcessor {
  def main(args: Array[String]): Unit = {
    val filename = "input.txt"
    var source: Option[Source] = None
    try {
      source = Some(Source.fromFile(filename))
      val resultList: List[(Char, Int)] = source.get.getLines()
        .zipWithIndex
        .flatMap { case (line, index) =>
          val trimmedLine = line.trim
          val firstChar = line.head
          val restOfString = line.tail.trim // Trim whitespace before parsing
          try {
            val number = restOfString.toInt
            Some((firstChar, number))
          } catch {
            case _: NumberFormatException =>
              println(s"Error: Failed to parse integer on line ${index + 1}. Input was: '$restOfString'")
              None
          }
        }
        .toList

      println("\n--- Final Parsed List ---")
      println(resultList)
      println("-------------------------")
    } catch {
      case e: java.io.FileNotFoundException =>
        println(s"Error: File '$filename' not found.")
        println("Please ensure the file is in the same directory as the compiled program.")
      case NonFatal(e) =>
        println(s"An unexpected error occurred: ${e.getMessage}")
    } finally {
      source.foreach(_.close())
    }
  }
}
