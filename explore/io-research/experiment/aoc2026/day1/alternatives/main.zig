const std = @import("std");

const Entry = struct {
    id: i64,
    count: u64,
};

fn moreFrequent(_: void, a: Entry, b: Entry) bool {
    return a.count > b.count;
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const input = try std.io.getStdIn().reader().readAllAlloc(allocator, 16 * 1024 * 1024);
    var counts = std.AutoHashMap(i64, u64).init(allocator);
    defer counts.deinit();

    var lines = std.mem.tokenizeAny(u8, input, " \r\n\t");
    while (lines.next()) |token| {
        const id = try std.fmt.parseInt(i64, token, 10);
        const result = try counts.getOrPut(id);
        if (!result.found_existing) result.value_ptr.* = 0;
        result.value_ptr.* += 1;
    }

    var ranked = std.ArrayList(Entry).init(allocator);
    var iterator = counts.iterator();
    while (iterator.next()) |item| {
        try ranked.append(.{ .id = item.key_ptr.*, .count = item.value_ptr.* });
    }
    std.mem.sort(Entry, ranked.items, {}, moreFrequent);

    const product = ranked.items[0].id * ranked.items[1].id * ranked.items[2].id;
    const stdout = std.io.getStdOut().writer();
    try stdout.print("{d}\n", .{product});
}
