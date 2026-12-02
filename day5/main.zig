const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day5/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var database_starts: [256]u64 = @splat(0);
    var database_ends: [256]u64 = @splat(0);

    var len: usize = 0;

    while (true) : (len += 1) {
        if (try reader.peekByte() == '\n') break;

        const start_str = try reader.takeDelimiter('-') orelse break;
        const start = try std.fmt.parseInt(u64, start_str, 10);

        const end_str = try reader.takeDelimiter('\n') orelse break;
        const end = try std.fmt.parseInt(u64, end_str, 10);

        // std.debug.print("start: {}, end: {}\n", .{ start, end });

        database_starts[len] = start;
        database_ends[len] = end;
    }

    reader.toss(1);

    var sum: u64 = 0;

    while (try reader.takeDelimiter('\n')) |line| {
        // std.debug.print("line: {s}\n", .{line});
        const item = try std.fmt.parseInt(u64, line, 10);

        for (database_starts, database_ends) |start, end| {
            if (start == 0 and end == 0) break;

            if (start <= item and item <= end) {
                sum += 1;
                break;
            }
        }
    }

    std.debug.print("sum1: {}\n", .{sum});

    var changes: u64 = 0;

    while (true) {
        for (0..database_starts.len) |i| {
            for (0..database_starts.len) |j| {
                if (i == j) continue;

                const start_1 = database_starts[i];
                const end_1 = database_ends[i];

                const start_2 = database_starts[j];
                const end_2 = database_ends[j];

                if (start_1 == 0 or start_2 == 0 or end_1 == 0 or end_2 == 0) {
                    continue;
                }

                if (end_1 < start_2 or end_2 < start_1) {
                    continue;
                } else if (start_1 < start_2 and end_2 < end_1) {
                    database_starts[j] = 0;
                    database_ends[j] = 0;
                    changes += 1;
                } else if (start_2 < start_1 and end_1 < end_2) {
                    database_starts[i] = 0;
                    database_ends[i] = 0;
                    changes += 1;
                } else if (start_2 <= start_1 and end_2 <= end_1) {
                    database_ends[j] = end_1;
                    database_starts[i] = 0;
                    database_ends[i] = 0;
                    changes += 1;
                } else if (start_1 <= start_2 and end_1 <= end_2) {
                    database_ends[i] = end_2;
                    database_starts[j] = 0;
                    database_ends[j] = 0;
                    changes += 1;
                } else {
                    std.debug.print("asdfsdfds", .{});
                }
            }
        }

        if (changes == 0) break;
        changes = 0;
    }

    sum = 0;

    for (database_starts, database_ends) |start, end| {
        if (start == 0 or end == 0) continue;

        sum += end - start + 1;
    }

    std.debug.print("sum2: {}\n", .{sum});
}
