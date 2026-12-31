const std = @import("std");

const vvp = @import("vvp.zig");
const xxhash = @import("xxhash.zig");

test "tb_avalanche" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const pairs = [_]struct { u8, u64 }{
        .{ 0x00, 0x123456789abcdef0 },
        .{ 0x10, 0x123456789abcdef0 },
        .{ 0x24, 0x123456789abcdef0 },
        .{ 0x27, 0x123456789abcdef0 },
    };

    // [0, 255]  =  2 bytes for  u8 mode
    // [0, 2^64) = 16 bytes for u64 x0
    var buffer: [32]u8 = undefined;

    for (pairs) |pair| {
        const mode, const x0 = pair;
        const len = mode & 0xF;

        const ref_mode: xxhash.XxHash3.AvalancheMode = switch (mode >> 4) {
            0b00 => .h3,
            0b01 => .h64,
            0b10 => .{ .rrmxmx = len },
            else => @panic("invalid avalanche mode"),
        };

        const args = [_]vvp.Argument{
            .{ "MODE", printHex(buffer[0..2], mode) },
            .{ "X0", printHex(buffer[2..18], x0) },
        };

        const tb_result = try vvp.run_test(gpa, io, "tb_avalanche", &args);
        defer gpa.free(tb_result);

        const x1 = std.mem.readInt(u64, tb_result[0..8], .little);
        const ref_x1 = xxhash.XxHash3.avalanche(ref_mode, x0);

        try expectEqual(ref_x1, x1, "mode: {any}, len: {d}, x0: 0x{X}\n", .{ mode, len, x0 });
    }
}

test "tb_derive_secret" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const seeds = [_]u64{
        0x0000000000000000,
        0x0000000000000001,
        0x123456789abcdef0,
        0xffffffffffffffff,
    };

    // [0, 2^64) = 16 bytes for u64 seed
    var buffer: [16]u8 = undefined;

    for (seeds) |seed| {
        const args = [_]vvp.Argument{
            .{ "SEED", printHex(&buffer, seed) },
        };

        const tb_result = try vvp.run_test(gpa, io, "tb_derive_secret", &args);
        defer gpa.free(tb_result);

        const secret = tb_result[0..192];
        const accumulator = xxhash.XxHash3.Accumulator.init(seed);

        try expectEqualSlices(u8, &accumulator.secret, secret, "seed: 0x{X}\n", .{seed});
    }
}

test "tb_hash_small" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const pairs = [_]struct { u64, []const u8 }{
        .{ 0x123456789abcdef0, "" },
        .{ 0xffffffffffffffff, "" },
        .{ 0x123456789abcdef0, "hi" },
        .{ 0xffffffffffffffff, "hi!" },
        .{ 0x123456789abcdef0, "hello" },
        .{ 0xffffffffffffffff, "hello :3" },
        .{ 0x123456789abcdef0, "laboratory" },
        .{ 0xffffffffffffffff, "let the sun rize" },
    };

    // [0, 2^64) = 16 bytes for  u64 seed
    // [0, 2^64) = 16 bytes for  u64 length
    //           = 32 bytes for 128b buffer
    var buffer: [64]u8 = undefined;

    for (pairs) |pair| {
        const seed, const string = pair;
        const len = string.len;

        const args = [_]vvp.Argument{
            .{ "SEED", printHex(buffer[0..16], seed) },
            .{ "LEN", printHex(buffer[16..32], len) },
            .{ "BUF", printHexStr(buffer[32..], string) },
        };

        const tb_result = try vvp.run_test(gpa, io, "tb_hash_small", &args);
        defer gpa.free(tb_result);

        const hash = std.mem.readInt(u64, tb_result[0..8], .little);
        const ref_hash = xxhash.XxHash3.hash(seed, string);

        try expectEqual(
            ref_hash,
            hash,
            "seed: 0x{X} length: {d} input: \"{s}\" ({s})\n",
            .{ seed, len, string, buffer[32..] },
        );
    }
}

test "tb_hash_medium" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const pairs = [_]struct { u64, []const u8 }{
        .{ 0x123456789abcdef0, "I left my keys home" },
        .{ 0xffffffffffffffff, "I left my keys home" },
        .{ 0x123456789abcdef0, "can someone please remind me to pick up fresh cilantro and red limes from the grocery store on my way home from the gym tonight?" },
        .{ 0xffffffffffffffff, "can someone please remind me to pick up fresh cilantro and red limes from the grocery store on my way home from the gym tonight?" },
    };

    // [0, 2^64) =  16 bytes for   u64 seed
    // [0, 2^64) =  16 bytes for   u64 length
    //           = 256 bytes for 1024b buffer
    var buffer: [512]u8 = undefined;

    for (pairs) |pair| {
        const seed, const string = pair;
        const len = string.len;

        const args = [_]vvp.Argument{
            .{ "SEED", printHex(buffer[0..16], seed) },
            .{ "LEN", printHex(buffer[16..32], len) },
            .{ "BUF", printHexStr(buffer[256..], string) },
        };

        const tb_result = try vvp.run_test(gpa, io, "tb_hash_medium", &args);
        defer gpa.free(tb_result);

        const hash = std.mem.readInt(u64, tb_result[0..8], .little);
        const ref_hash = xxhash.XxHash3.hash(seed, string);

        try expectEqual(
            ref_hash,
            hash,
            "seed: 0x{X} length: {d} input: \"{s}\" ({s})\n",
            .{ seed, len, string, buffer[256..] },
        );
    }
}

fn printHex(buffer: []u8, value: anytype) []const u8 {
    const len = std.fmt.printInt(buffer, value, 16, .lower, .{});

    return buffer[0..len];
}

fn printHexStr(buffer: []u8, input: []const u8) []const u8 {
    const charset = "0123456789abcdef";

    @memset(buffer, '0');

    for (input, 0..) |b, i| {
        buffer[i * 2 + 0] = charset[b >> 4];
        buffer[i * 2 + 1] = charset[b & 15];
    }

    return buffer;
}

inline fn expectEqualSlices(comptime T: type, expected: []const T, actual: []const T, comptime fmt: []const u8, args: anytype) !void {
    std.testing.expectEqualSlices(T, expected, actual) catch |err| {
        std.debug.print(fmt, args);

        return err;
    };
}

inline fn expectEqual(expected: anytype, actual: anytype, comptime fmt: []const u8, args: anytype) !void {
    std.testing.expectEqual(expected, actual) catch |err| {
        std.debug.print(fmt, args);

        return err;
    };
}
