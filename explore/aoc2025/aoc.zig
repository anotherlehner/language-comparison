const std = @import("std");
const fs = std.fs;
const mem = std.mem;
const io = std.io;
const fmt = std.fmt;

const ParseLineError = error{
    LineTooShort,
    InvalidDirectionCode,
    CouldNotParseNumber,
};

const Turn = struct {
    dir_code: u8,
    num: i32,
};

const allocator = std.testing.allocator;

fn parseLine(line: []const u8) ParseLineError!Turn {
    if (line.len < 2) {
        return ParseLineError.LineTooShort;
    }

    const char_code = line[0];
    const num_string = line[1..];

    if (char_code != 'L' and char_code != 'R') {
        return ParseLineError.InvalidDirectionCode;
    }

    const num = try fmt.parseInt(i32, num_string, 10);

    return Turn{ .dir_code = char_code, .num = num };
}

fn loadFile(all: mem.Allocator, file_path: []const u8) ![]Turn {
    const data = try fs.cwd().readFileAlloc(all, file_path, 10 * 1024 * 1024);
    defer all.free(data);

    var lines = mem.split(u8, data, "\n");

    var turns = std.ArrayList(Turn).init(all);
    defer turns.deinit();

    while (lines.next()) |line| {
        if (mem.trim(u8, line, mem.whitespace).len == 0) {
            continue;
        }

        const turn = try parseLine(line);

        try turns.append(turn);
    }

    return turns.toOwnedSlice();
}

fn enterCombination(turns: []const Turn) !void {
    var scale: i32 = 50;
    var passed_zero: i32 = 0;

    const writer = io.getStdOut().writer();

    for (turns) |turn| {
        try writer.print("  Direction: {c}, Value: {d}\n", .{ turn.dir_code, turn.num });

        switch (turn.dir_code) {
            'L' => {
                scale -= turn.num;
                if (scale < 0) {
                    scale += 100;
                }
            },
            'R' => {
                scale += turn.num;
                if (scale > 99) {
                    scale -= 100;
                }
            },
            else => unreachable,
        }

        if (scale == 0) {
            passed_zero += 1;
        }
    }

    try writer.print(" Scale: {d}, passed zero: {d} times.\n", .{ scale, passed_zero });
}

pub fn main() !void {
    const input_file_path = "input.txt";

    const turns = try loadFile(allocator, input_file_path);

    defer allocator.free(turns);

    if (turns.len == 0) {
        std.debug.print("The resulting list is empty.\n", .{});
    } else {
        try enterCombination(turns);
    }
}
