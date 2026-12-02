const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day3/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var sum1: u64 = 0;
    var sum2: u64 = 0;

    while (try reader.takeDelimiter('\n')) |line| {
        {
            const best = std.mem.findMax(u8, line);

            if (best == line.len - 1) {
                const second_best = std.mem.findMax(u8, line[0..best]);

                const charge = @as(u64, line[second_best] - '0') * 10 + @as(u64, line[best] - '0');

                // std.debug.print("line: {s}, charge: {}\n", .{ line, charge });

                sum1 += charge;
            } else {
                const second_best = std.mem.findMax(u8, line[best + 1 .. line.len]);

                // std.debug.print("line[best+1..line.len] = {s}\n", .{line[best + 1 .. line.len]});

                const charge = @as(u64, line[best] - '0') * 10 + @as(u64, line[second_best + best + 1] - '0');
                // std.debug.print("line: {s}, charge: {}\n", .{ line, charge });

                sum1 += charge;
            }
        }
        {
            var charge: u64 = 0;
            var last_best: usize = 0;

            for (0..12) |i| {
                const remaining = 11 - i;

                const sub_line = line[last_best .. line.len - remaining];

                const best = std.mem.findMax(u8, sub_line);

                last_best += best + 1;

                const best_num = sub_line[best] - '0';

                charge += std.math.pow(u64, 10, remaining) * best_num;

                // std.debug.print("sub line: {s}\n", .{sub_line});
                // std.debug.print("best: {}\n", .{best_num});
            }

            sum2 += charge;
        }
    }

    std.debug.print("sum1: {}\n", .{sum1});
    std.debug.print("sum2: {}\n", .{sum2});
}
