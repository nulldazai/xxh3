const std = @import("std");

const Allocator = std.mem.Allocator;
const Io = std.Io;

pub const Argument = [2][]const u8;

pub fn run_test(gpa: Allocator, io: Io, name: []const u8, args: []const Argument) ![]u8 {
    // bash ./test/vvp.sh [name] +KEY=VALUE
    const argv = try gpa.alloc([]const u8, 3 + args.len);
    defer gpa.free(argv);

    @memcpy(argv[0..3], &[_][]const u8{ "bash", "./test/vvp.sh", name });

    for (args, 3..) |kv, i| {
        argv[i] = try std.fmt.allocPrint(gpa, "+{s}={s}", .{ kv[0], kv[1] });
    }

    defer for (argv[3..]) |arg| gpa.free(arg);

    const proc = try std.process.run(gpa, io, .{ .argv = argv });
    defer gpa.free(proc.stderr);

    if (proc.stderr.len != 0) std.debug.print("{s}\n", .{proc.stderr});
    if (!proc.term.success()) return error.ProcessFailure;

    return proc.stdout;
}
