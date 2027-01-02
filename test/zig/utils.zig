const std = @import("std");

const rotl = std.math.rotl;

// source: https://github.com/ziglang/zig/blob/18ce961fca33704095d3d09ddbc34703164812d0/lib/std/hash/xxhash.zig
pub const xxh3 = struct {
    const default_secret: [192]u8 = .{
        0xb8, 0xfe, 0x6c, 0x39, 0x23, 0xa4, 0x4b, 0xbe, 0x7c, 0x01, 0x81, 0x2c, 0xf7, 0x21, 0xad, 0x1c,
        0xde, 0xd4, 0x6d, 0xe9, 0x83, 0x90, 0x97, 0xdb, 0x72, 0x40, 0xa4, 0xa4, 0xb7, 0xb3, 0x67, 0x1f,
        0xcb, 0x79, 0xe6, 0x4e, 0xcc, 0xc0, 0xe5, 0x78, 0x82, 0x5a, 0xd0, 0x7d, 0xcc, 0xff, 0x72, 0x21,
        0xb8, 0x08, 0x46, 0x74, 0xf7, 0x43, 0x24, 0x8e, 0xe0, 0x35, 0x90, 0xe6, 0x81, 0x3a, 0x26, 0x4c,
        0x3c, 0x28, 0x52, 0xbb, 0x91, 0xc3, 0x00, 0xcb, 0x88, 0xd0, 0x65, 0x8b, 0x1b, 0x53, 0x2e, 0xa3,
        0x71, 0x64, 0x48, 0x97, 0xa2, 0x0d, 0xf9, 0x4e, 0x38, 0x19, 0xef, 0x46, 0xa9, 0xde, 0xac, 0xd8,
        0xa8, 0xfa, 0x76, 0x3f, 0xe3, 0x9c, 0x34, 0x3f, 0xf9, 0xdc, 0xbb, 0xc7, 0xc7, 0x0b, 0x4f, 0x1d,
        0x8a, 0x51, 0xe0, 0x4b, 0xcd, 0xb4, 0x59, 0x31, 0xc8, 0x9f, 0x7e, 0xc9, 0xd9, 0x78, 0x73, 0x64,
        0xea, 0xc5, 0xac, 0x83, 0x34, 0xd3, 0xeb, 0xc3, 0xc5, 0x81, 0xa0, 0xff, 0xfa, 0x13, 0x63, 0xeb,
        0x17, 0x0d, 0xdd, 0x51, 0xb7, 0xf0, 0xda, 0x49, 0xd3, 0x16, 0x55, 0x26, 0x29, 0xd4, 0x68, 0x9e,
        0x2b, 0x16, 0xbe, 0x58, 0x7d, 0x47, 0xa1, 0xfc, 0x8f, 0xf8, 0xb8, 0xd1, 0x7a, 0xd0, 0x31, 0xce,
        0x45, 0xcb, 0x3a, 0x8f, 0x95, 0x16, 0x04, 0x28, 0xaf, 0xd7, 0xfb, 0xca, 0xbb, 0x4b, 0x40, 0x7e,
    };

    pub const AvalancheMode = union(enum) { h3, h64, rrmxmx: u64 };

    pub inline fn avalanche(mode: AvalancheMode, x0: u64) u64 {
        switch (mode) {
            .h3 => {
                const x1 = (x0 ^ (x0 >> 37)) *% 0x165667919E3779F9;

                return x1 ^ (x1 >> 32);
            },
            .h64 => {
                const x1 = (x0 ^ (x0 >> 33)) *% 0xC2B2AE3D27D4EB4F;
                const x2 = (x1 ^ (x1 >> 29)) *% 0x165667B19E3779F9;

                return x2 ^ (x2 >> 32);
            },
            .rrmxmx => |len| {
                const x1 = (x0 ^ rotl(u64, x0, 49) ^ rotl(u64, x0, 24)) *% 0x9FB21C651E98DF25;
                const x2 = (x1 ^ ((x1 >> 35) +% len)) *% 0x9FB21C651E98DF25;

                return x2 ^ (x2 >> 28);
            },
        }
    }

    pub inline fn derive_secret(seed: u64) [192]u8 {
        var secret: [24]u64 = @bitCast(default_secret);

        for (0..12) |idx| {
            secret[idx * 2] +%= seed;
            secret[idx * 2 + 1] -%= seed;
        }

        return @bitCast(secret);
    }

    pub inline fn hash(seed: u64, input: anytype) u64 {
        return std.hash.XxHash3.hash(seed, input);
    }
};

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
