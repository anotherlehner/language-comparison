import scala.io.Source
import scala.util.{Try, Failure, Success}

object Solution extends App {
  sealed trait Direction
  case object Left extends Direction
  case object Right extends Direction

  def parseLine(line: String): Try[(Direction, Int)] = {
    if (line.length < 2) return Failure(new IllegalArgumentException(s"Input line too short: $line"))
    val (dirChar, numStr) = (line.head, line.tail)
    for {
      num <- Try(numStr.toInt)
      dir <- dirChar match {
        case 'L' => Success(Left)
        case 'R' => Success(Right)
        case c   => Failure(new IllegalArgumentException(s"Invalid direction code '$c'"))
      }
    } yield (dir, num)
  }

  def loadFile(filePath: String): List[(Direction, Int)] = {
    Try {
      Source.fromFile(filePath).getLines().filter(_.nonEmpty).flatMap { line =>
        parseLine(line.trim) match {
          case Success(turn) => Some(turn)
          case Failure(e)    => 
            System.err.println(s"Parsing error: ${e.getMessage}")
            None
        }
      }.toList
    }.recover {
      case e: java.io.FileNotFoundException => 
        System.err.println(s"Error: File not found at path: $filePath"); List.empty
      case e: Exception => 
        System.err.println(s"An unexpected error occurred: ${e.toString}"); List.empty
    }.get
  }

  def enterCombination(turns: List[(Direction, Int)]): Unit = {
    val (finalScale, finalPassedZero) = turns.foldLeft((50, 0)) { case ((scale, passedZero), (dir, num)) =>
      val sign = if (dir == Left) -1 else 1
      var newScale = (scale + (sign * num)) % 100
      if (newScale < 0) newScale += 100
      val newPassedZero = if (newScale == 0) passedZero + 1 else passedZero
      (newScale, newPassedZero)
    }
    println(s"Scale: $finalScale, passed zero: $finalPassedZero times.")
  }

  val inputFilePath = "input.txt"
  val turns = loadFile(inputFilePath)
  if (turns.isEmpty) {
    println("The resulting list is empty.")
  } else {
    println("Starting combination entry...")
    enterCombination(turns)
  }
}
