//! CRC-32 as the frame needs it: IEEE 802.3, reflected, polynomial 0xEDB88320.
//!
//! `std.hash.Crc32` walks one byte at a time through a single table, so each byte
//! waits on the previous byte's load. A frame encode hashes the whole payload, and
//! at 12.67 MB that walk costs more than filling the payload does. This computes
//! the same checksum eight bytes per round from eight tables, which removes seven
//! of every eight dependent loads.
//!
//! The output is bit-identical to `std.hash.Crc32.hash`; the test below checks
//! every length from 0 to 4096 against it rather than trusting the tables.

const std = @import("std");

const polynomial: u32 = 0xEDB88320;

const tables: [8][256]u32 = blk: {
    @setEvalBranchQuota(100_000);
    var result: [8][256]u32 = undefined;
    for (0..256) |index| {
        var crc: u32 = @intCast(index);
        for (0..8) |_| {
            crc = if (crc & 1 != 0) (crc >> 1) ^ polynomial else crc >> 1;
        }
        result[0][index] = crc;
    }
    for (1..8) |level| {
        for (0..256) |index| {
            const previous = result[level - 1][index];
            result[level][index] = (previous >> 8) ^ result[0][previous & 0xFF];
        }
    }
    break :blk result;
};

pub fn hash(bytes: []const u8) u32 {
    var crc: u32 = 0xFFFFFFFF;
    var index: usize = 0;
    while (index + 8 <= bytes.len) : (index += 8) {
        const mixed = std.mem.readInt(u64, bytes[index..][0..8], .little) ^ @as(u64, crc);
        crc = tables[7][@as(u8, @truncate(mixed))] ^
            tables[6][@as(u8, @truncate(mixed >> 8))] ^
            tables[5][@as(u8, @truncate(mixed >> 16))] ^
            tables[4][@as(u8, @truncate(mixed >> 24))] ^
            tables[3][@as(u8, @truncate(mixed >> 32))] ^
            tables[2][@as(u8, @truncate(mixed >> 40))] ^
            tables[1][@as(u8, @truncate(mixed >> 48))] ^
            tables[0][@as(u8, @truncate(mixed >> 56))];
    }
    while (index < bytes.len) : (index += 1) {
        crc = (crc >> 8) ^ tables[0][@as(u8, @truncate(crc ^ bytes[index]))];
    }
    return ~crc;
}

test "known vectors" {
    try std.testing.expectEqual(@as(u32, 0x00000000), hash(""));
    try std.testing.expectEqual(@as(u32, 0xCBF43926), hash("123456789"));
}

test "matches the standard implementation at every length" {
    var buffer: [4096]u8 = undefined;
    var state: u32 = 0x1234_5678;
    for (&buffer) |*byte| {
        state = state *% 1_664_525 +% 1_013_904_223;
        byte.* = @truncate(state >> 16);
    }
    for (0..buffer.len + 1) |length| {
        try std.testing.expectEqual(
            std.hash.Crc32.hash(buffer[0..length]),
            hash(buffer[0..length]),
        );
    }
}

test "matches the standard implementation on a large buffer" {
    var buffer: [100_003]u8 = undefined;
    var state: u32 = 0x0BAD_F00D;
    for (&buffer) |*byte| {
        state = state *% 1_664_525 +% 1_013_904_223;
        byte.* = @truncate(state >> 11);
    }
    try std.testing.expectEqual(std.hash.Crc32.hash(&buffer), hash(&buffer));
}
