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
