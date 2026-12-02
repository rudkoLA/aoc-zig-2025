const std = @import("std");

const Particle = struct {
    start_row: u16,
    row: u16,
    column: u16,

    fn toStartIndex(self: Particle) u16 {
        return self.start_row * 144 + self.column;
    }

    fn toIndex(self: Particle) u16 {
        return self.row * 144 + self.column;
    }
};

pub fn main(init: std.process.Init) !void {
    const io: std.Io = init.io;
    const gpa = init.gpa;

    const cwd = std.Io.Dir.cwd();

    const file = try cwd.openFile(io, "./day7/input.txt", .{});
    defer file.close(io);

    var read_buf: [1 << 12]u8 = undefined;

    var file_reader = file.reader(io, &read_buf);

    const reader = &file_reader.interface;

    var beams: std.ArrayList(usize) = .empty;
    defer beams.deinit(gpa);

    const first_line = (try reader.takeDelimiter('\n')).?;

    const start = std.mem.findScalar(u8, first_line, 'S').?;

    try beams.append(gpa, start);

    var sum1: u64 = 0;

    var splits: [74 * 144]bool = @splat(false);
    var splits_row: usize = 0;

    while (try reader.takeDelimiter('\n')) |line| {
        defer splits_row += 1;
        for (line, 0..) |char, i| {
            if (char == '^') {
                splits[splits_row * 144 + i] = true;
            }
        }

        const items = try gpa.dupe(usize, beams.items);
        defer gpa.free(items);

        for (items) |beam_pos| {
            if (line[beam_pos] == '^') {
                sum1 += 1;

                var changed: bool = false;

                const beam_index = std.mem.findScalar(usize, beams.items, beam_pos).?;

                if (beam_pos != 0) {
                    if (std.mem.findScalar(usize, beams.items, beam_pos - 1)) |_| {} else {
                        beams.items[beam_index] = beam_pos - 1;
                        changed = true;
                    }
                }

                if (beam_pos != line.len - 1) {
                    if (std.mem.findScalar(usize, beams.items, beam_pos + 1)) |_| {} else {
                        if (changed) {
                            try beams.append(gpa, beam_pos + 1);
                        } else {
                            beams.items[beam_index] = beam_pos + 1;
                            changed = true;
                        }
                    }
                }

                if (!changed) {
                    _ = beams.swapRemove(beam_index);
                }
            }
        }
    }

    std.debug.print("sum1: {}\n", .{sum1});

    var sum2: u64 = 0;

    var particle_stack: [1024]Particle = undefined;
    particle_stack[0] = .{
        .start_row = 0,
        .row = 0,
        .column = @intCast(start),
    };

    var particle_stack_len: usize = 1;

    var particle_map: std.AutoHashMap(u16, Particle) = .init(gpa);
    defer particle_map.deinit();

    try particle_map.ensureTotalCapacity(256);

    var particle_sum_dict: std.AutoHashMap(u16, u64) = .init(gpa);
    defer particle_sum_dict.deinit();

    outer: while (particle_stack_len != 0) {
        var current = particle_stack[particle_stack_len - 1];

        while (!splits[current.toIndex()]) {
            current.row += 1;

            if (current.row > 71) {
                particle_stack_len -= 1;

                var parent = particle_map.get(current.toStartIndex()).?;

                if (parent.column > current.column) {
                    continue :outer;
                }

                current = parent;

                while (true) {
                    if (particle_map.get(current.toStartIndex())) |parent_not_nan| {
                        parent = parent_not_nan;
                    } else {
                        sum2 = particle_sum_dict.get(current.toIndex()).?;

                        break :outer;
                    }

                    const parent_sum = try particle_sum_dict.getOrPut(parent.toIndex());

                    if (parent_sum.found_existing) {
                        parent_sum.value_ptr.* += particle_sum_dict.get(current.toIndex()).?;
                    } else {
                        parent_sum.value_ptr.* = particle_sum_dict.get(current.toIndex()).?;
                    }

                    if (parent.column > current.column) {
                        continue :outer;
                    }

                    current = parent;
                }
            }
        }

        if (particle_sum_dict.get(current.toIndex())) |sum| {
            particle_stack_len -= 1;

            var parent = particle_map.get(current.toStartIndex()).?;

            var parent_sum = try particle_sum_dict.getOrPut(parent.toIndex());

            if (parent_sum.found_existing) {
                parent_sum.value_ptr.* += sum;
            } else {
                parent_sum.value_ptr.* = sum;
            }

            if (parent.column > current.column) {
                continue :outer;
            }

            current = parent;

            while (true) {
                parent = particle_map.get(current.toStartIndex()).?;

                parent_sum = try particle_sum_dict.getOrPut(parent.toIndex());

                if (parent_sum.found_existing) {
                    parent_sum.value_ptr.* += particle_sum_dict.get(current.toIndex()).?;
                } else {
                    parent_sum.value_ptr.* = particle_sum_dict.get(current.toIndex()).?;
                }

                if (parent.column > current.column) {
                    continue :outer;
                }

                current = parent;
            }
        }

        particle_stack[particle_stack_len - 1] = .{
            .start_row = current.row + 1,
            .row = current.row + 1,
            .column = current.column + 1,
        };

        particle_stack[particle_stack_len] = .{
            .start_row = current.row + 1,
            .row = current.row + 1,
            .column = current.column - 1,
        };

        try particle_map.put((current.row + 1) * 144 + current.column + 1, current);
        try particle_map.put((current.row + 1) * 144 + current.column - 1, current);

        try particle_sum_dict.put(current.toIndex(), 1);

        particle_stack_len += 1;
    }

    std.debug.print("sum2: {}\n", .{sum2});
}
