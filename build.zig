const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    // const optimize = b.standardOptimizeOption(.{});

    const harness = b.addModule("external", .{
        .root_source_file = b.path("test/zig/harness.zig"),
        .target = target,
    });

    const harness_tests = b.addTest(.{
        .root_module = harness,
    });

    const run_harness_tests = b.addRunArtifact(harness_tests);

    for ([_][]const u8{ "src", "test" }) |name| {
        var dir = b.root.openDir(b.graph.io, name, .{ .iterate = true }) catch @panic("failed to open dir");
        defer dir.close(b.graph.io);

        var walker = dir.walk(b.allocator) catch @panic("OOM");
        defer walker.deinit();

        while (walker.next(b.graph.io) catch @panic("walk failed")) |entry| {
            if (entry.kind == .file) {
                const rel_path = b.pathJoin(&.{ name, entry.path });

                run_harness_tests.addFileInput(b.path(rel_path));
            }
        }
    }

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_harness_tests.step);
}
