import org.json.JSONArray
import org.json.JSONObject
import java.io.File

private const val STOP_SIGNAL = "__STOP__"

class Adventure(
    data: Map<String, Any?>,
    private val readLineFn: () -> String? = { readlnOrNull() }
) {
    private val rooms: MutableMap<String, MutableMap<String, Any?>> =
        toMutableStringMap(data["rooms"])
    private val messages: Map<String, String> =
        (data["messages"] as? Map<*, *>)?.entries?.associate {
            it.key.toString() to (it.value?.toString() ?: "")
        } ?: emptyMap()
    private var current: String = data["start"]?.toString() ?: ""
    private val treasure: String = data["treasure_room"]?.toString() ?: ""
    private val inventory: MutableList<String> = mutableListOf()

    fun run() {
        say("welcome")
        say("goal")
        while (current != treasure) {
            showStatus()
            val line = prompt()
            if (line == null || handle(line.trim()) == STOP_SIGNAL) {
                break
            }
        }
    }

    private fun say(key: String, value: Any? = "") {
        val template = messages[key].orEmpty()
        println(template.replace("{}", value?.toString().orEmpty()))
    }

    private fun prompt(): String? {
        print(messages["prompt"].orEmpty())
        System.out.flush()
        return readLineFn()
    }

    private fun room(): MutableMap<String, Any?> =
        rooms.getOrPut(current) { mutableMapOf() }

    @Suppress("UNCHECKED_CAST")
    private fun exits(): MutableMap<String, String> {
        val currentRoom = room()
        val existing = currentRoom["exits"] as? MutableMap<String, String>
        if (existing != null) return existing

        val created = mutableMapOf<String, String>()
        currentRoom["exits"] = created
        return created
    }

    @Suppress("UNCHECKED_CAST")
    private fun roomItems(): MutableList<String> {
        val currentRoom = room()
        val existing = currentRoom["items"] as? MutableList<String>
        if (existing != null) return existing

        val created = mutableListOf<String>()
        currentRoom["items"] = created
        return created
    }

    private fun carrying(vararg items: String): Boolean =
        items.all { it in inventory }

    private fun titleCase(text: String): String =
        Regex("\\p{Alpha}+").replace(text) { match ->
            match.value.lowercase().replaceFirstChar { it.titlecase() }
        }

    private fun showStatus() {
        println(RULE)
        say("location", current)
        room()["description"]?.let { println(it) }
        val roomExits = exits()
        if (roomExits.isNotEmpty()) {
            say("exits", roomExits.keys.joinToString(", "))
        }
        val items = roomItems()
        if (items.isNotEmpty()) {
            say("items", items.joinToString(", "))
        }
        println(RULE)
    }

    private fun showInventory() {
        if (inventory.isEmpty()) {
            say("inventory_empty")
        } else {
            say("inventory", inventory.joinToString(", "))
        }
    }

    // Returns STOP_SIGNAL when the game should end.
    private fun handle(input: String): String? {
        val words = input.lowercase().split(Regex("\\s+")).filter { it.isNotEmpty() }
        if (words.isEmpty()) return null

        val action = words.first()
        val arguments = if (words.size > 1) words.drop(1) else emptyList()

        return when (action) {
            "quit", "exit" -> {
                say("quit")
                STOP_SIGNAL
            }
            "go" -> {
                if (arguments.isEmpty()) {
                    say("go_where")
                    null
                } else {
                    go(arguments.first())
                }
            }
            "get", "take" -> {
                if (arguments.isEmpty()) say("get_what")
                else take(titleCase(arguments.joinToString(" ")))
                null
            }
            "drop" -> {
                if (arguments.isEmpty()) say("drop_what")
                else drop(titleCase(arguments.joinToString(" ")))
                null
            }
            "look" -> {
                showStatus()
                null
            }
            "inventory", "i" -> {
                showInventory()
                null
            }
            "help" -> {
                say("help")
                null
            }
            else -> {
                say("unknown", input)
                null
            }
        }
    }

    private fun go(direction: String): String? = when {
        current == "Entrance Hall" && direction == "east" -> {
            unlockDoor()
            null
        }
        isChestOpenable() -> openChest(direction)
        direction in exits() -> arrive(exits().getValue(direction))
        else -> {
            say("cannot_go", direction)
            null
        }
    }

    private fun unlockDoor() {
        if (!carrying("Old Key")) {
            say("door_sealed")
            return
        }

        say("door_opens")
        exits()["east"] = "Storage Room"
        current = "Storage Room"
    }

    private fun isChestOpenable(): Boolean =
        current == "Storage Room" &&
            carrying("Machete", "Old Key") &&
            "Treasure Chamber" !in exits().values

    private fun openChest(direction: String): String? {
        say("chest_opens")
        exits()["east"] = "Treasure Chamber"
        return if (direction == "east") {
            arrive("Treasure Chamber")
        } else {
            say("path_open")
            null
        }
    }

    private fun arrive(destination: String): String? {
        current = destination
        if (current == treasure) {
            say("game_over")
            say("win")
            return STOP_SIGNAL
        }
        return null
    }

    private fun take(item: String) {
        transfer(item, roomItems(), inventory, "picked_up", "no_item")
    }

    private fun drop(item: String) {
        transfer(item, inventory, roomItems(), "dropped", "not_carrying")
    }

    private fun transfer(
        item: String,
        from: MutableList<String>,
        to: MutableList<String>,
        successKey: String,
        failureKey: String
    ) {
        val index = from.indexOf(item)
        if (index >= 0) {
            to.add(from.removeAt(index))
            say(successKey, item)
        } else {
            say(failureKey, item)
        }
    }

    companion object {
        private const val RULE = "--------------------------------------------------"
    }
}

private fun toMutableStringMap(source: Any?): MutableMap<String, MutableMap<String, Any?>> {
    val outer = mutableMapOf<String, MutableMap<String, Any?>>()
    val map = source as? Map<*, *> ?: return outer
    for ((k, v) in map) {
        val inner = mutableMapOf<String, Any?>()
        if (v is Map<*, *>) {
            for ((ik, iv) in v) {
                inner[ik.toString()] = when (iv) {
                    is MutableList<*> -> iv.map { it.toString() }.toMutableList()
                    is List<*> -> iv.map { it.toString() }.toMutableList()
                    is MutableMap<*, *> -> iv.entries.associate { it.key.toString() to it.value.toString() }.toMutableMap()
                    else -> iv
                }
            }
        }
        outer[k.toString()] = inner
    }
    return outer
}

private fun jsonToAny(value: Any?): Any? = when (value) {
    is JSONObject -> value.keys().asSequence().associateWith { jsonToAny(value.get(it)) }.toMutableMap()
    is JSONArray -> (0 until value.length()).map { jsonToAny(value.get(it)) }.toMutableList()
    JSONObject.NULL -> null
    else -> value
}

fun main() {
    val rawJson = File("data.json").readText()
    val parsed = jsonToAny(JSONObject(rawJson)) as? Map<String, Any?> ?: emptyMap()
    Adventure(parsed).run()
}