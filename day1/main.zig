const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day1/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);
    const reader = &file_reader.interface;

    var sum: i64 = 50;

    var p1_count: u64 = 0;

    var p2_count: u64 = 0;

    while (try reader.takeDelimiter('\n')) |line| {
        const sign: i64 = if (line[0] == 'R') -1 else 1;

        const num = try std.fmt.parseInt(usize, line[1..], 10);

        for (0..num) |_| {
            sum += sign;

            if (try std.math.mod(i64, sum, 100) == 0) {
                p2_count += 1;
            }
        }

        if (try std.math.mod(i64, sum, 100) == 0) {
            p1_count += 1;
        }

    }

    std.debug.print("sum: {}\n", .{sum});

    std.debug.print("part1 count: {}\n", .{p1_count});
    std.debug.print("part2 count: {}\n", .{p2_count});
}
