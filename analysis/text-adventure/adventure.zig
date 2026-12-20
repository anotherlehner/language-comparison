const std = @import("std");
const Value = std.json.Value;
const Allocator = std.mem.Allocator;
const Strings = std.array_list.Managed([]const u8);

extern "c" fn fopen(path: [*:0]const u8, mode: [*:0]const u8) ?*anyopaque;
extern "c" fn fclose(file: *anyopaque) c_int;
extern "c" fn ferror(file: *anyopaque) c_int;
extern "c" fn fread(ptr: [*]u8, size: usize, count: usize, file: *anyopaque) usize;
extern "c" fn getchar() c_int;
extern "c" fn write(fd: c_int, ptr: [*]const u8, count: usize) isize;

const stdout = Output{};
const Output = struct {
    fn writeAll(_: Output, bytes: []const u8) !void {
        var left = bytes;
        while (left.len > 0) {
            const count = write(1, left.ptr, left.len);
            if (count <= 0) return error.WriteFailed;
            left = left[@intCast(count)..];
        }
    }

    fn writeByte(self: Output, byte: u8) !void {
        try self.writeAll(&.{byte});
    }

    fn writeByteNTimes(self: Output, byte: u8, count: usize) !void {
        for (0..count) |_| try self.writeByte(byte);
    }
};

const Game = struct {
    allocator: Allocator,
    rooms: *Value,
    messages: *Value,
    current: []const u8,
    treasure: []const u8,
    inventory: Strings,
    active: bool,
};

fn readFile(allocator: Allocator) ![]const u8 {
    const file = fopen("data.json", "rb") orelse return error.OpenFailed;
    defer _ = fclose(file);
    var result = std.array_list.Managed(u8).init(allocator);
    var buffer: [4096]u8 = undefined;
    while (true) {
        const count = fread(&buffer, 1, buffer.len, file);
        if (count == 0) {
            if (ferror(file) != 0) return error.ReadFailed;
            break;
        }
        try result.appendSlice(buffer[0..count]);
    }
    return result.items;
}

fn readLine(allocator: Allocator) !?[]const u8 {
    var line = std.array_list.Managed(u8).init(allocator);
    while (true) {
        const char = getchar();
        if (char < 0) return if (line.items.len == 0) null else line.items;
        if (char == 10) return line.items;
        try line.append(@intCast(char));
    }
}

fn field(value: *Value, key: []const u8) *Value {
    return value.object.getPtr(key).?;
}

fn text(value: *Value, key: []const u8) []const u8 {
    return field(value, key).string;
}

fn eql(left: []const u8, right: []const u8) bool {
    return std.mem.eql(u8, left, right);
}

fn say(game: *Game, key: []const u8, value: []const u8) !void {
    var parts = std.mem.splitSequence(u8, text(game.messages, key), "{}");
    try stdout.writeAll(parts.next().?);
    while (parts.next()) |part| {
        try stdout.writeAll(value);
        try stdout.writeAll(part);
    }
    try stdout.writeByte('\n');
}

fn join(allocator: Allocator, items: []const []const u8) ![]const u8 {
    return std.mem.join(allocator, ", ", items);
}

fn currentRoom(game: *Game) *Value {
    return field(game.rooms, game.current);
}

fn sayList(game: *Game, key: []const u8, items: []const []const u8) !void {
    if (items.len > 0) try say(game, key, try join(game.allocator, items));
}

fn status(game: *Game) !void {
    const room = currentRoom(game);
    const exits = &field(room, "exits").object;
    const items = field(room, "items").array.items;

    try stdout.writeByteNTimes('-', 50);
    try stdout.writeByte('\n');
    try say(game, "location", game.current);
    try stdout.writeAll(text(room, "description"));
    try stdout.writeByte('\n');
    try sayList(game, "exits", exits.keys());
    if (items.len > 0) {
        var names = Strings.init(game.allocator);
        for (items) |item| try names.append(item.string);
        try sayList(game, "items", names.items);
    }
    try stdout.writeByteNTimes('-', 50);
    try stdout.writeByte('\n');
}

fn index(items: []const []const u8, name: []const u8) ?usize {
    for (items, 0..) |item, i| {
        if (eql(item, name)) return i;
    }
    return null;
}

fn roomItem(items: []const Value, name: []const u8) ?usize {
    for (items, 0..) |item, i| {
        if (eql(item.string, name)) return i;
    }
    return null;
}

fn hasItem(game: *Game, name: []const u8) bool {
    return index(game.inventory.items, name) != null;
}

fn title(item: []u8) void {
    var start = true;
    for (item) |*char| {
        if (std.ascii.isAlphabetic(char.*)) {
            char.* = if (start) std.ascii.toUpper(char.*) else std.ascii.toLower(char.*);
            start = false;
        } else {
            start = true;
        }
    }
}

fn setExit(game: *Game, room: *Value, direction: []const u8, destination: []const u8) !void {
    try field(room, "exits").object.put(game.allocator, direction, .{ .string = destination });
}

fn enterRoom(game: *Game, destination: []const u8) !void {
    game.current = destination;
    if (eql(destination, game.treasure)) {
        try say(game, "game_over", "");
        try say(game, "win", "");
        game.active = false;
    }
}

fn openEntranceDoor(game: *Game) !void {
    try say(game, "door_opens", "");
    try setExit(game, currentRoom(game), "east", "Storage Room");
    game.current = "Storage Room";
}

fn hasTreasureExit(room: *Value) bool {
    return field(room, "exits").object.contains("Treasure Chamber");
}

fn openChest(game: *Game, room: *Value, direction: []const u8) !void {
    try say(game, "chest_opens", "");
    try setExit(game, room, "east", "Treasure Chamber");
    if (eql(direction, "east")) {
        try enterRoom(game, "Treasure Chamber");
    } else {
        try say(game, "path_open", "");
    }
}

fn movePlayer(game: *Game, direction: []const u8) !void {
    const room = currentRoom(game);
    const exits = &field(room, "exits").object;

    if (eql(game.current, "Entrance Hall") and eql(direction, "east")) {
        if (hasItem(game, "Old Key")) {
            try openEntranceDoor(game);
        } else {
            try say(game, "door_sealed", "");
        }
    } else if (eql(game.current, "Storage Room") and
        hasItem(game, "Machete") and
        hasItem(game, "Old Key") and
        !hasTreasureExit(room))
    {
        try openChest(game, room, direction);
    } else if (exits.get(direction)) |destination| {
        try enterRoom(game, destination.string);
    } else {
        try say(game, "cannot_go", direction);
    }
}

fn transferItem(game: *Game, name: []const u8, dropping: bool) !void {
    const items = &field(currentRoom(game), "items").array;
    if (dropping) {
        if (index(game.inventory.items, name)) |item_index| {
            const moved = game.inventory.orderedRemove(item_index);
            try items.append(.{ .string = moved });
            try say(game, "dropped", name);
        } else {
            try say(game, "not_carrying", name);
        }
    } else if (roomItem(items.items, name)) |item_index| {
        const moved = items.orderedRemove(item_index);
        try game.inventory.append(moved.string);
        try say(game, "picked_up", name);
    } else {
        try say(game, "no_item", name);
    }
}

fn handleItemCommand(game: *Game, action: []const u8, args: []const []const u8) !void {
    const dropping = eql(action, "drop");
    if (args.len == 0) {
        try say(game, if (dropping) "drop_what" else "get_what", "");
        return;
    }

    const name = try std.mem.join(game.allocator, " ", args);
    title(name);
    try transferItem(game, name, dropping);
}

fn showInventory(game: *Game) !void {
    if (game.inventory.items.len == 0) {
        try say(game, "inventory_empty", "");
    } else {
        try sayList(game, "inventory", game.inventory.items);
    }
}

fn tokenize(allocator: Allocator, command: []const u8) !Strings {
    const lower = try std.ascii.allocLowerString(allocator, command);
    var result = Strings.init(allocator);
    var tokens = std.mem.tokenizeAny(u8, lower, " \t\r\n\x0b\x0c");
    while (tokens.next()) |token| try result.append(token);
    return result;
}

fn handleGoCommand(game: *Game, args: []const []const u8) !void {
    if (args.len == 0) {
        try say(game, "go_where", "");
    } else {
        try movePlayer(game, args[0]);
    }
}

fn processCommand(game: *Game, command: []const u8) !void {
    const tokens = try tokenize(game.allocator, command);
    if (tokens.items.len == 0) return;

    const action = tokens.items[0];
    const args = tokens.items[1..];
    if (eql(action, "quit") or eql(action, "exit")) {
        try say(game, "quit", "");
        game.active = false;
    } else if (eql(action, "look")) {
        try status(game);
    } else if (eql(action, "help")) {
        try say(game, "help", "");
    } else if (eql(action, "inventory") or eql(action, "i")) {
        try showInventory(game);
    } else if (eql(action, "go")) {
        try handleGoCommand(game, args);
    } else if (eql(action, "get") or eql(action, "take") or eql(action, "drop")) {
        try handleItemCommand(game, action, args);
    } else {
        try say(game, "unknown", command);
    }
}

fn runGame(game: *Game) !void {
    try say(game, "welcome", "");
    try say(game, "goal", "");
    while (game.active and !eql(game.current, game.treasure)) {
        try status(game);
        try stdout.writeAll(text(game.messages, "prompt"));
        const line = (try readLine(game.allocator)) orelse break;
        const command = std.mem.trim(u8, line, " \t\r\n\x0b\x0c");
        if (command.len > 0) try processCommand(game, command);
    }
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const source = try readFile(allocator);
    var data = try std.json.parseFromSliceLeaky(Value, allocator, source, .{});
    var game = Game{
        .allocator = allocator,
        .rooms = field(&data, "rooms"),
        .messages = field(&data, "messages"),
        .current = text(&data, "start"),
        .treasure = text(&data, "treasure_room"),
        .inventory = Strings.init(allocator),
        .active = true,
    };
    try runGame(&game);
}
