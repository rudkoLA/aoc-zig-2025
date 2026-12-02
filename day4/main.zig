const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day4/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var row_size: usize = 0;

    var row_index: usize = 0;

    const size = 144;

    var forklifts: [size * size]i8 = @splat(0);

    while (try reader.takeDelimiter('\n')) |line| {
        if (row_size == 0) {
            row_size = line.len;
        } else if (row_size != line.len) {
            return;
        }

        for (line, 0..) |value, index| {
            if (value == '@') {
                forklifts[(row_index + 0) * size + index + 0] -= 1;
                forklifts[(row_index + 0) * size + index + 1] -= 1;
                forklifts[(row_index + 0) * size + index + 2] -= 1;
                forklifts[(row_index + 1) * size + index + 0] -= 1;
                forklifts[(row_index + 1) * size + index + 1] += 8;
                forklifts[(row_index + 1) * size + index + 2] -= 1;
                forklifts[(row_index + 2) * size + index + 0] -= 1;
                forklifts[(row_index + 2) * size + index + 1] -= 1;
                forklifts[(row_index + 2) * size + index + 2] -= 1;
            }
        }
        row_index += 1;
    }

    var sum: u64 = 0;

    for (1..row_size + 1) |i| {
        for (1..row_size + 1) |j| {
            if (forklifts[i * size + j] > 4) {
                sum += 1;
            }
        }
    }

    std.debug.print("sum1: {}\n", .{sum});

    sum = 0;

    while (true) {
        var changed: u64 = 0;

        for (1..row_size + 1) |i| {
            for (1..row_size + 1) |j| {
                if (forklifts[i * size + j] > 4) {
                    forklifts[(i - 1) * size + j - 1] += 1;
                    forklifts[(i - 1) * size + j + 0] += 1;
                    forklifts[(i - 1) * size + j + 1] += 1;
                    forklifts[(i + 0) * size + j - 1] += 1;
                    forklifts[(i + 0) * size + j + 0] -= 8;
                    forklifts[(i + 0) * size + j + 1] += 1;
                    forklifts[(i + 1) * size + j - 1] += 1;
                    forklifts[(i + 1) * size + j + 0] += 1;
                    forklifts[(i + 1) * size + j + 1] += 1;

                    changed += 1;
                }
            }
        }

        sum += changed;

        if (changed == 0) {
            break;
        }
    }

    std.debug.print("sum2: {}\n", .{sum});
}
