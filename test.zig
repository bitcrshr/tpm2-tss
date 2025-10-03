test "get info" {
    const std = @import("std");
    const fapi = @cImport({
        @cInclude("tss2_common.h");
        @cInclude("tss2_fapi.h");
    });

    const out = fapi.Fapi_GetInfo(null, null);
    std.debug.print("out: {d}\n", .{out});
}
