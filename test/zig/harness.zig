const std = @import("std");

const vvp = @import("vvp.zig");
const xxhash = @import("xxhash.zig");

test "tb_avalanche" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const tb_result = try vvp.run_test(gpa, io, "tb_avalanche");
    defer gpa.free(tb_result);

    const length = tb_result[0];
    var i: usize = 0;

    while (i < length) : (i += 1) {
        const off = (i * 17) + 1;

        const len = tb_result[off] & 0xF;
        const mode: xxhash.XxHash3.AvalancheMode = switch (tb_result[off] >> 6) {
            0b00 => .h3,
            0b01 => .h64,
            0b10 => .{ .rrmxmx = len },
            else => @panic("invalid avalanche mode"),
        };
        const x0 = std.mem.readInt(u64, tb_result[(off + 1)..][0..8], .little);
        const x1 = std.mem.readInt(u64, tb_result[(off + 9)..][0..8], .little);

        const ref_x1 = xxhash.XxHash3.avalanche(mode, x0);

        std.testing.expectEqual(ref_x1, x1) catch |err| {
            std.debug.print("mode: {any}, len: {d}, x0: 0x{X}\n", .{ mode, len, x0 });

            return err;
        };
    }
}

test "tb_derive_secret" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const tb_result = try vvp.run_test(gpa, io, "tb_derive_secret");
    defer gpa.free(tb_result);

    const length = tb_result[0];
    var i: usize = 0;

    while (i < length) : (i += 1) {
        const off = (i * 200) + 1;

        const seed = std.mem.readInt(u64, tb_result[off..][0..8], .little);
        const secret = tb_result[(off + 8)..][0..192];

        const accumulator = xxhash.XxHash3.Accumulator.init(seed);

        std.testing.expectEqualSlices(u8, &accumulator.secret, secret) catch |err| {
            std.debug.print("seed: 0x{X}\n", .{seed});

            return err;
        };
    }
}

test "tb_hash_small" {
    const gpa = std.testing.allocator;
    const io = std.testing.io;

    const tb_result = try vvp.run_test(gpa, io, "tb_hash_small");
    defer gpa.free(tb_result);

    const length = tb_result[0];
    var i: usize = 0;

    while (i < length) : (i += 1) {
        const off = (i * 40) + 1;

        const seed = std.mem.readInt(u64, tb_result[off..][0..8], .little);
        const len = std.mem.readInt(u64, tb_result[(off + 8)..][0..8], .little);
        const buffer = tb_result[(off + 16)..][0..len];
        const hash = std.mem.readInt(u64, tb_result[(off + 32)..][0..8], .little);

        const ref_hash = xxhash.XxHash3.hash(seed, buffer);

        std.testing.expectEqual(ref_hash, hash) catch |err| {
            std.debug.print("seed: 0x{X} length: {d} input: {any}\n", .{ seed, len, buffer });

            return err;
        };
    }
}
