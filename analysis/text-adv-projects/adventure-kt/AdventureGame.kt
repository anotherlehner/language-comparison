import com.google.gson.Gson
import com.google.gson.reflect.TypeToken
import java.io.File

// --- Data Classes for Game Structure ---
data class RoomData(val id: String, val description: String, val items: List<String>, val exits: Map<String, String>)
data class GameData(val rooms: List<RoomData>, val startRoomId: String)
data class Room(val id: String, val description: String, val items: MutableList<String>, val exits: Map<String, String>)

// --- Main Game Logic ---
class AdventureGame(private val rooms: Map<String, Room>, private var currentRoomId: String) {
    private val inventory = mutableListOf<String>()

    fun run() {
        println("Welcome to the Kotlin Text Adventure!")
        println("Type 'help' for a list of commands.")
        
        while (true) {
            val currentRoom = rooms[currentRoomId] ?: break
            println("\n--- ${currentRoom.id} ---")
            println(currentRoom.description)
            
            if (currentRoom.items.isNotEmpty()) {
                println("You see the following items: ${currentRoom.items.joinToString()}")
            }

            print("> ")
            val input = readlnOrNull()?.trim()?.lowercase() ?: continue
            
            if (input == "quit") {
                println("Goodbye!")
                break
            }
            
            processCommand(input)
        }
    }

    private fun processCommand(input: String) {
        val parts = input.split(" ", limit = 2)
        val command = parts[0]
        val argument = parts.getOrElse(1) { "" }

        when (command) {
            "go" -> move(argument)
            "take", "pickup" -> pickUpItem(argument)
            "drop" -> dropItem(argument)
            "inventory", "inv" -> showInventory()
            "look" -> describeRoom()
            "help" -> showHelp()
            else -> println("Unknown command: $command. Type 'help'.")
        }
    }

    private fun move(direction: String) {
        val currentRoom = rooms[currentRoomId] ?: return
        val newRoomId = currentRoom.exits[direction]
        
        if (newRoomId != null) {
            if (rooms.containsKey(newRoomId)) {
                currentRoomId = newRoomId
            } else {
                println("Error: Room $newRoomId not found.")
            }
        } else {
            println("You can't go that way.")
        }
    }

    private fun pickUpItem(itemName: String) {
        val currentRoom = rooms[currentRoomId] ?: return
        val item = currentRoom.items.find { it.lowercase() == itemName }

        if (item != null) {
            currentRoom.items.remove(item)
            inventory.add(item)
            println("You picked up the $item.")
        } else {
            println("There is no $itemName here.")
        }
    }

    private fun dropItem(itemName: String) {
        val item = inventory.find { it.lowercase() == itemName }

        if (item != null) {
            inventory.remove(item)
            rooms[currentRoomId]?.items?.add(item)
            println("You dropped the $item.")
        } else {
            println("You don't have a $itemName.")
        }
    }

    private fun showInventory() {
        if (inventory.isNotEmpty()) {
            println("Inventory: ${inventory.joinToString()}")
        } else {
            println("Your inventory is empty.")
        }
    }

    private fun describeRoom() {
        rooms[currentRoomId]?.let {
            println(it.description)
            println("Exits: ${it.exits.keys.joinToString()}")
            if (it.items.isNotEmpty()) {
                println("Items here: ${it.items.joinToString()}")
            }
        }
    }

    private fun showHelp() {
        println("Available commands:")
        println("  go [direction] - Move to a new room (e.g., go north)")
        println("  take [item] - Pick up an item (e.g., take key)")
        println("  drop [item] - Drop an item from your inventory")
        println("  inventory - View the items you are carrying")
        println("  look - Repeat the room description and exits")
        println("  quit - Exit the game")
    }
}

// --- Utility for Loading Data ---
object GameLoader {
    private val GSON = Gson()

    fun loadGame(fileName: String): AdventureGame? {
        try {
            val jsonString = File(fileName).readText()
            val gameData = GSON.fromJson(jsonString, GameData::class.java)

            val roomsMap = gameData.rooms.associate { 
                it.id to Room(it.id, it.description, it.items.toMutableList(), it.exits)
            }
            
            return AdventureGame(roomsMap, gameData.startRoomId)
        } catch (e: Exception) {
            println("Error loading game data: ${e.message}")
            return null
        }
    }
}

// --- Main Entry Point ---
fun main() {
    val game = GameLoader.loadGame("game_data.json")
    game?.run()
}

