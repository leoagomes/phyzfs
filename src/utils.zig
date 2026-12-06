const std = @import("std");

// TODO: make this a build config
pub const max_path = 1024;

pub fn asConstSlice(cstr: [*c]const u8) ?[]const u8 {
    if (cstr == null) return null;
    return std.mem.span(cstr);
}

pub fn toZ(
    buf: [max_path:0]u8,
    path: []const u8,
) error{NameTooLong}![:0]const u8 {
    if (path.len > max_path)
        return error.NameTooLong;
    @memcpy(buf[0..path.len], path);
    buf[path.len] = 0;
    return buf[0..path.len :0];
}
