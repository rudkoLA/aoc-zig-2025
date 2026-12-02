const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day2/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var sum1: u64 = 0;
    var sum2: u64 = 0;

    while (true) {
        const start_str = try reader.takeDelimiter('-') orelse break;
        const end_str = try reader.takeDelimiter(',') orelse break;

        const start = try std.fmt.parseInt(u64, std.mem.trim(u8, start_str, " \n"), 10);
        const end = try std.fmt.parseInt(u64, std.mem.trim(u8, end_str, " \n"), 10);

        for (start..end + 1) |value| {
            const digits = std.math.log(u64, 10, value) + 1;

            if (digits % 2 == 0 and (value / std.math.pow(u64, 10, digits / 2) == value % std.math.pow(u64, 10, digits / 2))) {
                sum1 += value;
            }

            for (1..digits / 2 + 1) |sequence_size| {
                const spacing = std.math.pow(u64, 10, sequence_size);

                if (digits % sequence_size == 0) {
                    const baseline = value % spacing;

                    for (1..digits / sequence_size) |pos| {
                        if (baseline != (value / std.math.pow(u64, spacing, digits / sequence_size - pos)) % spacing) {
                            break;
                        }
                    } else {
                        sum2 += value;
                        break;
                    }
                }
            }
        }
    }

    std.debug.print("sum1: {}\n", .{sum1});
    std.debug.print("sum2: {}\n", .{sum2});
}
