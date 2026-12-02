const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day6/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var nums_mult: [1024]u64 = @splat(1);
    var nums_add: [1024]u64 = @splat(0);

    var line_index: usize = 0;
    var index: usize = 0;

    outer: while (line_index < 4) {
        while (reader.peekByte() catch break :outer == ' ') {
            reader.toss(1);
        }

        if (try reader.peekByte() == '\n') {
            index = 0;
            line_index += 1;
            reader.toss(1);

            continue;
        }

        const str = try reader.takeDelimiter(' ') orelse break;

        // std.debug.print("str: {s}, len: {}\n", .{ str, str.len });

        const num = try std.fmt.parseInt(u64, str, 10);

        nums_mult[index] *= num;
        nums_add[index] += num;

        index += 1;

        // std.debug.print("nums_mult[index]: {}, nums_add[index]: {}\n", .{ nums_mult[index], nums_add[index] });
    }

    var sum1: u64 = 0;

    index = 0;

    outer2: while (true) : (index += 1) {
        while (reader.peekByte() catch break :outer2 == ' ') {
            reader.toss(1);
        }

        if (try reader.peekByte() == '\n') {
            index = 0;
            line_index += 1;
            reader.toss(1);
        }

        const op = reader.takeByte() catch break;

        // std.debug.print("op: {c}\n", .{op});

        if (op == '*') {
            sum1 += nums_mult[index];
        } else {
            sum1 += nums_add[index];
        }
    }

    std.debug.print("sum1: {}\n", .{sum1});

    // part 2

    try file_reader.seekTo(0);

    var nums: [5 * 4 * 1024]u8 = @splat(0);

    for (0..5) |i| {
        const read_bytes = (try reader.takeDelimiter('\n')).?;

        @memcpy(nums[1024 * 4 * i .. 1024 * 4 * (i + 1)][0..read_bytes.len], read_bytes);
    }

    reader.buffer = &read_buf;

    var progress_number: u64 = 0;
    var current_op_is_mult: bool = false;

    var sum2: u64 = 0;

    for (nums[0 .. 1024 * 4], nums[1024 * 4 .. 1024 * 4 * 2], nums[1024 * 4 * 2 .. 1024 * 4 * 3], nums[1024 * 4 * 3 .. 1024 * 4 * 4], nums[1024 * 4 * 4 .. 1024 * 4 * 5]) |num1, num2, num3, num4, op| {
        if (num1 == 0 or num2 == 0 or num3 == 0 or num4 == 0 or op == 0) break;
        if (num1 == '\n' or num2 == '\n' or num3 == '\n' or num4 == '\n' or op == '\n') break;

        if (num1 == ' ' and num2 == ' ' and num3 == ' ' and num4 == ' ' and op == ' ') {
            sum2 += progress_number;

            progress_number = 0;
        }

        if (op == '*') {
            current_op_is_mult = true;
            progress_number = 1;
        } else if (op == '+') {
            current_op_is_mult = false;
            progress_number = 0;
        }

        var current_number: u64 = 0;

        if (num1 != ' ') {
            current_number += num1 - '0';
        }

        if (num2 != ' ') {
            current_number *= 10;
            current_number += num2 - '0';
        }

        if (num3 != ' ') {
            current_number *= 10;
            current_number += num3 - '0';
        }

        if (num4 != ' ') {
            current_number *= 10;
            current_number += num4 - '0';
        }

        if (current_op_is_mult) {
            progress_number *= current_number;
        } else {
            progress_number += current_number;
        }

        // std.debug.print("num1: {c}, num2: {c}, num3: {c}, op: {c}, progress_number: {}, current_number: {}\n", .{num1, num2, num3, op, progress_number, current_number});
    }

    std.debug.print("sum2: {}\n", .{sum2});
}
