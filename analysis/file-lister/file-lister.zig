pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    const dir = try std.fs.cwd().openDir(".", .{ .iterate = true });
    defer dir.close();

    try stdout.writeAll("--- Contents of Current Directory: ---\n");

    var iterator = dir.iterate();

    while (try iterator.next()) |entry| {
        try stdout.print("{s}\n", .{entry.name});
    }

    try stdout.writeAll("------------------------------------\n");
}

const std = @import("std");
