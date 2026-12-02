const std = @import("std");

pub fn build(b: *std.Build) void {
    // $ls root_id 8
    // ^ needed for zigscient (day9)
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const check = b.step("check", "Check all days");

    const days: usize = 9;

    for (1..days + 1) |day| {
        const day_str = b.fmt("day{}", .{day});

        const exe = b.addExecutable(.{
            .name = day_str,
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("day{}/main.zig", .{day})),

                .target = target,
                .optimize = optimize,
            }),
        });

        check.dependOn(&exe.step);

        b.installArtifact(exe);

        const run_step = b.step(day_str, b.fmt("Run day{}", .{day}));

        const run_cmd = b.addRunArtifact(exe);

        run_step.dependOn(&run_cmd.step);

        run_cmd.step.dependOn(b.getInstallStep());
    }
}
