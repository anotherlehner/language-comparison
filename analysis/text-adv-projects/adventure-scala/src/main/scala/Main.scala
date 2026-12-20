import scala.io.StdIn.readLine
import upickle.default.{ReadWriter, macroRW, read}
import scala.collection.mutable.{Map => MMap, Set => MSet}

object TextAdventure extends App:
  case class Room(description: String, exits: Map[String, String], items: MSet[String])

  object Room:
    implicit val rw: ReadWriter[Room] = macroRW
  
  val roomsJson = """
  {
    "start": {
      "description": "You are standing at the entrance of a dark cave. A rusty torch lies on the ground.",
      "exits": {
        "north": "chamber1"
      },
      "items": ["torch", "rock"]
    },
    "chamber1": {
      "description": "This is a small, damp chamber. You see a glint of metal in the corner.",
      "exits": {
        "south": "start",
        "east": "treasury"
      },
      "items": ["coin"]
    },
    "treasury": {
      "description": "A huge room filled with gold! But the exit is collapsing.",
      "exits": {
        "west": "chamber1"
      },
      "items": ["crown"]
    }
  }
  """
  
  val gameData: Map[String, Room] = read[Map[String, Room]](roomsJson)
  
  var currentRoomId: String = "start"
  val inventory: MSet[String] = MSet.empty[String]

  def getCurrentRoom(): Room = gameData(currentRoomId)

  def displayRoom(): Unit =
    val currentRoom = getCurrentRoom()
    println(s"\n** ${currentRoomId.toUpperCase()} **")
    println(currentRoom.description)
    if currentRoom.items.nonEmpty then
      println(s"You see: ${currentRoom.items.mkString(", ")}")
    println(s"Exits: ${currentRoom.exits.keys.mkString(", ")}")
    
  def handleMove(direction: String): Unit =
    getCurrentRoom().exits.get(direction) match
      case Some(nextRoomId) =>
        currentRoomId = nextRoomId
        displayRoom()
      case None =>
        println("You can't go that way.")

  def handleTake(itemName: String): Unit =
    val roomItems = getCurrentRoom().items
    if roomItems.contains(itemName) then
      roomItems.remove(itemName)
      inventory.add(itemName)
      println(s"You take the $itemName.")
    else
      println(s"There is no $itemName here.")

  def handleDrop(itemName: String): Unit =
    if inventory.contains(itemName) then
      inventory.remove(itemName)
      getCurrentRoom().items.add(itemName)
      println(s"You drop the $itemName.")
    else
      println(s"You are not carrying a $itemName.")

  def handleInventory(): Unit =
    if inventory.isEmpty then
      println("Your inventory is empty.")
    else
      println(s"Inventory: ${inventory.mkString(", ")}")
      
  println("Welcome to the Minimalist Text Adventure!")
  displayRoom()

  var running = true
  while running do
    print("> ")
    val input = readLine().toLowerCase().split("\\s+").toList
    
    input match
      case "quit" :: _ =>
        running = false
        println("Goodbye!")
      case "go" :: direction :: Nil =>
        handleMove(direction)
      case "take" :: item :: Nil if input.size == 2 => 
        handleTake(item)
      case "get" :: item :: Nil if input.size == 2 =>
        handleTake(item)
      case "drop" :: item :: Nil if input.size == 2 =>
        handleDrop(item)
      case "inventory" :: Nil | "inv" :: Nil | "i" :: Nil =>
        handleInventory()
      case "look" :: Nil =>
        displayRoom()
      case _ =>
        println("Invalid command. Try: go [direction], take [item], drop [item], inventory, look, or quit.")