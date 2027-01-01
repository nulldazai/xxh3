const std = @import("std");

pub const hex = struct {
    pub fn int(buffer: []u8, value: anytype) []const u8 {
        const len = std.fmt.printInt(buffer, value, 16, .lower, .{});

        return buffer[0..len];
    }

    pub fn buf(buffer: []u8, input: []const u8) []const u8 {
        const charset = "0123456789abcdef";

        @memset(buffer, '0');

        for (input, 0..) |b, i| {
            buffer[i * 2 + 0] = charset[b >> 4];
            buffer[i * 2 + 1] = charset[b & 15];
        }

        return buffer;
    }
};

pub fn genStr(comptime len: usize) [len]u8 {
    return comptime blk: {
        @setEvalBranchQuota(100000);

        var buf: [len]u8 = undefined;
        var rng = std.Random.DefaultPrng.init(89423);
        const random = rng.random();
        const charset = " qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM";

        for (&buf) |*slot| {
            slot.* = charset[random.intRangeLessThan(usize, 0, charset.len)];
        }

        break :blk buf;
    };
}

pub inline fn expectEqualSlices(comptime T: type, expected: []const T, actual: []const T, comptime fmt: []const u8, args: anytype) !void {
    std.testing.expectEqualSlices(T, expected, actual) catch |err| {
        std.debug.print(fmt, args);

        return err;
    };
}

pub inline fn expectEqual(expected: anytype, actual: anytype, comptime fmt: []const u8, args: anytype) !void {
    std.testing.expectEqual(expected, actual) catch |err| {
        std.debug.print(fmt, args);

        return err;
    };
}
