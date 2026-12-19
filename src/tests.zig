const std = @import("std");

test {
    _ = @import("base64.zig");
    _ = @import("chunks.zig");
    _ = @import("costmodel.zig");
    _ = @import("crc32_fast.zig");
    _ = @import("frame.zig");
    _ = @import("fixture_json.zig");
    _ = @import("ipc_fixture.zig");
    _ = @import("ipc_zstd.zig");
    _ = @import("ipc_int64.zig");
    _ = @import("json_int64.zig");
    _ = @import("schema.zig");
    _ = @import("schema_general.zig");
    _ = @import("select.zig");
    _ = @import("shm_lane.zig");
    _ = @import("fuzz.zig");
    _ = @import("root.zig");
}

test "package version is the release version" {
    const arrowlane = @import("root.zig");
    try std.testing.expectEqualStrings("0.3.1", arrowlane.VERSION);
    const producer = "arrowlane-zig/" ++ arrowlane.VERSION;
    try std.testing.expectEqualStrings(producer, arrowlane.fixture_json.producer);
    try std.testing.expectEqualStrings(producer, arrowlane.ipc_fixture.producer);
    try std.testing.expectEqualStrings(producer, arrowlane.ipc_int64.producer);
    try std.testing.expectEqualStrings(producer, arrowlane.ipc_zstd.producer);
    try std.testing.expectEqualStrings(producer, arrowlane.json_int64.producer);
}
