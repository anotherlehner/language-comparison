//> using dep com.lihaoyi::ujson:4.4.3

import java.util.Locale

import scala.collection.mutable
import scala.io.{Source, StdIn}
import scala.util.Using
import ujson.*

final class Game(data: Value):
  private val rooms = data("rooms")
  private val messages = data("messages")
  private val treasure = data("treasure_room").str
  private var current = data("start").str
  private val inventory = mutable.ArrayBuffer.empty[String]
  private var active = true

  private def say(key: String, value: String = ""): Unit =
    println(messages(key).str.replace("{}", value))

  private def sayList(key: String, values: Iterable[String]): Unit =
    if values.nonEmpty then say(key, values.mkString(", "))

  private def room: Value = rooms(current)

  private def displayStatus(): Unit =
    val currentRoom = room
    println("-" * 50)
    say("location", current)
    println(currentRoom("description").str)
    val exits = currentRoom("exits").obj
    val items = currentRoom("items").arr
    sayList("exits", exits.keys.toSeq)
    sayList("items", items.map(_.str))
    println("-" * 50)

  private def enter(destination: String): Unit =
    current = destination
    if current == treasure then
      say("game_over")
      say("win")
      active = false

  private def move(direction: String): Unit =
    val exits = room("exits").obj
    if current == "Entrance Hall" && direction == "east" then
      if inventory.contains("Old Key") then
        say("door_opens")
        exits("east") = Str("Storage Room")
        enter("Storage Room")
      else say("door_sealed")
    else if current == "Storage Room"
      && inventory.contains("Machete")
      && inventory.contains("Old Key")
      && !exits.contains("Treasure Chamber")
    then
      say("chest_opens")
      exits("east") = Str("Treasure Chamber")
      if direction == "east" then enter("Treasure Chamber")
      else say("path_open")
    else
      exits.get(direction) match
        case Some(destination) => enter(destination.str)
        case None              => say("cannot_go", direction)

  private def title(text: String): String =
    val result = new StringBuilder
    var previousCased = false
    text.foreach { character =>
      result.append(
        if previousCased then character.toLower else Character.toTitleCase(character)
      )
      previousCased = character.toLower != character.toUpper
    }
    result.toString

  private def transferItem(rawName: String, taking: Boolean): Unit =
    val name = title(rawName)
    val roomItems = room("items").arr
    val index =
      if taking then roomItems.indexWhere(_.str == name)
      else inventory.indexOf(name)

    if index < 0 then say(if taking then "no_item" else "not_carrying", name)
    else if taking then
      roomItems.remove(index)
      inventory += name
      say("picked_up", name)
    else
      inventory.remove(index)
      roomItems += Str(name)
      say("dropped", name)

  private def handleItemCommand(args: List[String], taking: Boolean): Unit =
    if args.isEmpty then say(if taking then "get_what" else "drop_what")
    else transferItem(args.mkString(" "), taking)

  private def showInventory(): Unit =
    if inventory.isEmpty then say("inventory_empty")
    else sayList("inventory", inventory)

  private def process(input: String): Unit =
    val words = input.toLowerCase(Locale.ROOT).split("\\s+").toList.filter(_.nonEmpty)
    words match
      case Nil => ()
      case action :: args =>
        action match
          case "quit" | "exit" =>
            say("quit")
            active = false
          case "go" =>
            if args.isEmpty then say("go_where") else move(args.head)
          case "get" | "take" => handleItemCommand(args, taking = true)
          case "drop"         => handleItemCommand(args, taking = false)
          case "look"         => displayStatus()
          case "inventory" | "i" => showInventory()
          case "help"         => say("help")
          case _              => say("unknown", input)

  def run(): Unit =
    say("welcome")
    say("goal")
    while active && current != treasure do
      displayStatus()
      print(messages("prompt").str)
      Console.flush()
      val input = StdIn.readLine()
      if input == null then active = false
      else process(input.trim)

object TextAdventure:
  def main(args: Array[String]): Unit =
    val data = Using.resource(Source.fromFile("data.json", "UTF-8")) { source =>
      ujson.read(source.mkString)
    }
    new Game(data).run()
