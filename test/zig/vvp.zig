const std = @import("std");

const Allocator = std.mem.Allocator;
const Io = std.Io;

pub fn run_test(gpa: Allocator, io: Io, name: []const u8) ![]u8 {
    const proc = try std.process.run(gpa, io, .{
        .argv = &.{ "bash", "./test/vvp.sh", name },
    });
    defer gpa.free(proc.stderr);

    return proc.stdout;
}
