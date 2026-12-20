using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace AdventureGame;

public static class Program
{
    public static void Main()
    {
        var json = File.ReadAllText("data.json");
        var options = new JsonSerializerOptions();
        options.Converters.Add(new DelegatingStringConverter<Exit>(s => new Exit(s), x => x.Destination));
        options.Converters.Add(new DelegatingStringConverter<Message>(s => new Message(s), x => x.Text));
        options.Converters.Add(new DelegatingStringConverter<Item>(s => new Item(s), x => x.Name));

        var world = JsonSerializer.Deserialize<World>(json, options)
            ?? throw new InvalidOperationException("Failed to deserialize data.json.");

        new Game(world).Run();
    }
}

internal sealed class World
{
    [JsonPropertyName("start")]
    public string Start { get; set; } = string.Empty;

    [JsonPropertyName("treasure_room")]
    public string TreasureRoom { get; set; } = string.Empty;

    [JsonPropertyName("rooms")]
    public Dictionary<string, Room> Rooms { get; set; } = new();

    [JsonPropertyName("messages")]
    public Dictionary<string, Message> Messages { get; set; } = new();
}

internal sealed class Room
{
    [JsonPropertyName("description")]
    public string Description { get; set; } = string.Empty;

    [JsonPropertyName("exits")]
    public Dictionary<string, Exit> Exits { get; set; } = new();

    [JsonPropertyName("items")]
    public List<Item> Items { get; set; } = new();
}

internal sealed class Exit
{
    public string Destination { get; }

    public Exit(string destination) => Destination = destination;
}

internal sealed class Message
{
    public string Text { get; }

    public Message(string text) => Text = text;
}

internal sealed class Item
{
    public string Name { get; }

    public Item(string name) => Name = name;
}

internal sealed class DelegatingStringConverter<T>(
    Func<string, T> factory,
    Func<T, string> selector) : JsonConverter<T>
{
    public override T? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        if (reader.TokenType == JsonTokenType.Null)
            return default;

        if (reader.TokenType != JsonTokenType.String)
            throw new JsonException($"Expected string token for {typeof(T).Name}, got {reader.TokenType}.");

        var value = reader.GetString() ?? string.Empty;
        return factory(value);
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options)
    {
        if (value is null)
        {
            writer.WriteNullValue();
            return;
        }

        writer.WriteStringValue(selector(value));
    }
}

internal sealed class Game
{
    private static readonly string Rule = new('-', 50);

    private readonly Dictionary<string, Room> _rooms;
    private readonly Dictionary<string, Message> _messages;
    private readonly List<Item> _inventory = new();
    private readonly string _treasure;
    private string _current;
    private bool _active = true;

    public Game(World world)
    {
        _rooms = world.Rooms;
        _messages = world.Messages;
        _current = world.Start;
        _treasure = world.TreasureRoom;
    }

    private void Say(string key, string value = "")
    {
        Console.WriteLine(_messages[key].Text.Replace("{}", value));
    }

    private void SayList(string key, IReadOnlyCollection<string> values)
    {
        if (values.Count > 0)
            Say(key, string.Join(", ", values));
    }

    private Room CurrentRoom => _rooms[_current];

    private Dictionary<string, Exit> Exits => CurrentRoom.Exits;

    private List<Item> RoomItems => CurrentRoom.Items;

    private void Status()
    {
        var room = CurrentRoom;
        Console.WriteLine(Rule);
        Say("location", _current);
        Console.WriteLine(room.Description);
        SayList("exits", room.Exits.Keys);
        SayList("items", room.Items.Select(item => item.Name).ToList());
        Console.WriteLine(Rule);
    }

    private void Enter(string destination)
    {
        _current = destination;
        if (_current == _treasure)
        {
            Say("game_over");
            Say("win");
            _active = false;
        }
    }

    private void Move(string direction)
    {
        var exits = Exits;
        if (_current == "Entrance Hall" && direction == "east")
        {
            if (_inventory.Any(item => item.Name == "Old Key"))
            {
                Say("door_opens");
                exits["east"] = new Exit("Storage Room");
                Enter("Storage Room");
            }
            else
            {
                Say("door_sealed");
            }
        }
        else if (_current == "Storage Room"
                 && _inventory.Any(item => item.Name == "Machete")
                 && _inventory.Any(item => item.Name == "Old Key")
                 && !exits.ContainsKey("Treasure Chamber"))
        {
            Say("chest_opens");
            exits["east"] = new Exit("Treasure Chamber");
            if (direction == "east")
            {
                Enter("Treasure Chamber");
            }
            else
            {
                Say("path_open");
            }
        }
        else if (exits.TryGetValue(direction, out var exit))
        {
            Enter(exit.Destination);
        }
        else
        {
            Say("cannot_go", direction);
        }
    }

    private void Transfer(string rawName, bool dropping)
    {
        var name = ToTitleCase(rawName);
        var roomItems = RoomItems;
        var source = dropping ? _inventory : roomItems;
        var destination = dropping ? roomItems : _inventory;

        var item = source.FirstOrDefault(candidate => candidate.Name == name);
        if (item is null)
        {
            Say(dropping ? "not_carrying" : "no_item", name);
            return;
        }

        source.Remove(item);
        destination.Add(item);
        Say(dropping ? "dropped" : "picked_up", name);
    }

    private void ShowInventory()
    {
        if (_inventory.Count == 0)
            Say("inventory_empty");
        else
            SayList("inventory", _inventory.Select(item => item.Name).ToList());
    }

    private void Handle(string input)
    {
        var command = input.Trim();
        if (command.Length == 0)
            return;

        var words = command.ToLowerInvariant().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        var argument = words.Length > 1 ? string.Join(' ', words[1..]) : string.Empty;

        switch (words[0])
        {
            case "quit":
            case "exit":
                Say("quit");
                _active = false;
                break;
            case "look":
                Status();
                break;
            case "help":
                Say("help");
                break;
            case "inventory":
            case "i":
                ShowInventory();
                break;
            case "go":
                if (words.Length < 2)
                    Say("go_where");
                else
                    Move(words[1]);
                break;
            case "get":
            case "take":
            case "drop":
                var dropping = words[0] == "drop";
                if (argument.Length == 0)
                    Say(dropping ? "drop_what" : "get_what");
                else
                    Transfer(argument, dropping);
                break;
            default:
                Say("unknown", command);
                break;
        }
    }

    public void Run()
    {
        Say("welcome");
        Say("goal");
        while (_active && _current != _treasure)
        {
            Status();
            Console.Write(_messages["prompt"].Text);
            var command = Console.ReadLine();
            if (command is null)
                break;
            Handle(command);
        }
    }

    private static string ToTitleCase(string text)
    {
        var result = new System.Text.StringBuilder(text.Length);
        var wordStart = true;
        foreach (var rune in text.EnumerateRunes())
        {
            if (wordStart)
                result.Append(Rune.ToUpperInvariant(rune));
            else
                result.Append(Rune.ToLowerInvariant(rune));

            wordStart = !Rune.IsLetter(rune);
        }
        return result.ToString();
    }
}