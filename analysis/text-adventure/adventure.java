import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class adventure {
    public static void main(String[] args) throws IOException {
        var mapper = new ObjectMapper();
        var world = mapper.readValue(Files.readString(Path.of("data.json")), World.class);
        new Game(world).run();
    }

    static final class World {
        public String start;

        @JsonProperty("treasure_room")
        public String treasureRoom;

        public Map<String, Room> rooms = new LinkedHashMap<>();
        public Map<String, Message> messages = new LinkedHashMap<>();
    }

    static final class Room {
        public String description;
        public Map<String, Exit> exits = new LinkedHashMap<>();
        public List<Item> items = new ArrayList<>();
    }

    static final class Exit {
        private final String destination;

        @JsonCreator(mode = JsonCreator.Mode.DELEGATING)
        public Exit(String destination) {
            this.destination = destination;
        }

        public String destination() {
            return destination;
        }
    }

    static final class Message {
        private final String text;

        @JsonCreator(mode = JsonCreator.Mode.DELEGATING)
        public Message(String text) {
            this.text = text;
        }

        public String text() {
            return text;
        }
    }

    static final class Item {
        private final String name;

        @JsonCreator(mode = JsonCreator.Mode.DELEGATING)
        public Item(String name) {
            this.name = name;
        }

        public String name() {
            return name;
        }
    }

    static final class Game {
        private static final String RULE = "-".repeat(50);

        private final Map<String, Room> rooms;
        private final Map<String, Message> messages;
        private final List<Item> inventory = new ArrayList<>();
        private final String treasure;
        private String current;
        private boolean active = true;

        Game(World world) {
            rooms = world.rooms;
            messages = world.messages;
            current = world.start;
            treasure = world.treasureRoom;
        }

        private void say(String key) {
            say(key, "");
        }

        private void say(String key, String value) {
            System.out.println(messages.get(key).text().replace("{}", value));
        }

        private void sayList(String key, List<String> values) {
            if (!values.isEmpty())
                say(key, String.join(", ", values));
        }

        private Room room() {
            return rooms.get(current);
        }

        private Map<String, Exit> exits() {
            return room().exits;
        }

        private List<Item> items() {
            return room().items;
        }

        private void status() {
            var room = room();
            System.out.println(RULE);
            say("location", current);
            System.out.println(room.description);
            sayList("exits", new ArrayList<>(room.exits.keySet()));
            sayList("items", room.items.stream().map(Item::name).toList());
            System.out.println(RULE);
        }

        private void enter(String destination) {
            current = destination;
            if (current.equals(treasure)) {
                say("game_over");
                say("win");
                active = false;
            }
        }

        private void move(String direction) {
            var exits = exits();
            if (current.equals("Entrance Hall") && direction.equals("east")) {
                if (inventory.stream().anyMatch(item -> item.name().equals("Old Key"))) {
                    say("door_opens");
                    exits.put("east", new Exit("Storage Room"));
                    enter("Storage Room");
                } else {
                    say("door_sealed");
                }
            } else if (current.equals("Storage Room")
                    && inventory.stream().anyMatch(item -> item.name().equals("Machete"))
                    && inventory.stream().anyMatch(item -> item.name().equals("Old Key"))
                    && !exits.containsKey("Treasure Chamber")) {
                say("chest_opens");
                exits.put("east", new Exit("Treasure Chamber"));
                if (direction.equals("east")) {
                    enter("Treasure Chamber");
                } else {
                    say("path_open");
                }
            } else if (exits.containsKey(direction))
                enter(exits.get(direction).destination());
            else
                say("cannot_go", direction);
        }

        private void transfer(String rawName, boolean dropping) {
            String name = titleCase(rawName);
            List<Item> roomItems = items();
            List<Item> source = dropping ? inventory : roomItems;
            List<Item> destination = dropping ? roomItems : inventory;
            Item item = source.stream()
                    .filter(candidate -> candidate.name().equals(name))
                    .findFirst()
                    .orElse(null);
            if (item == null) {
                say(dropping ? "not_carrying" : "no_item", name);
                return;
            }
            source.remove(item);
            destination.add(item);
            say(dropping ? "dropped" : "picked_up", name);
        }

        private void showInventory() {
            if (inventory.isEmpty())
                say("inventory_empty");
            else
                sayList("inventory", inventory.stream().map(Item::name).toList());
        }

        private void handle(String input) {
            String command = input.strip();
            if (command.isEmpty())
                return;

            String[] words = command.toLowerCase(Locale.ROOT).split("\\s+");
            String argument = words.length > 1
                    ? String.join(" ", Arrays.copyOfRange(words, 1, words.length))
                    : "";
            switch (words[0]) {
                case "quit", "exit" -> {
                    say("quit");
                    active = false;
                }
                case "look" -> status();
                case "help" -> say("help");
                case "inventory", "i" -> showInventory();
                case "go" -> {
                    if (words.length < 2)
                        say("go_where");
                    else
                        move(words[1]);
                }
                case "get", "take", "drop" -> {
                    boolean dropping = words[0].equals("drop");
                    if (argument.isEmpty())
                        say(dropping ? "drop_what" : "get_what");
                    else
                        transfer(argument, dropping);
                }
                default -> say("unknown", command);
            }
        }

        void run() throws IOException {
            say("welcome");
            say("goal");
            var input = new BufferedReader(new InputStreamReader(System.in));
            while (active && !current.equals(treasure)) {
                status();
                System.out.print(messages.get("prompt").text());
                System.out.flush();
                String command = input.readLine();
                if (command == null)
                    break;
                handle(command);
            }
        }

        private static String titleCase(String text) {
            var result = new StringBuilder();
            boolean wordStart = true;
            for (int codePoint : text.codePoints().toArray()) {
                result.appendCodePoint(
                        wordStart
                                ? Character.toTitleCase(codePoint)
                                : Character.toLowerCase(codePoint));
                wordStart = !Character.isLetter(codePoint);
            }
            return result.toString();
        }
    }
}
