const std = @import("std");

const errors = @import("errors.zig");
const Error = errors.Error;

pub const PathBuf = struct {
    buf: [max_path_len:0]u8,

    const max_path_len = 1024;

    pub fn readSlice(
        self: *PathBuf,
        slice: []const u8,
    ) error{NameTooLong}![:0]const u8 {
        if (slice.len > max_path_len)
            return error.NameTooLong;
        @memcpy(self.buf[0..slice.len], slice);
        self.buf[slice.len] = 0;
        return self.buf[0..slice.len :0];
    }
};

pub fn asConstSlice(cstr: [*c]const u8) ?[]const u8 {
    if (cstr == null) return null;
    return std.mem.span(cstr);
}

pub fn wrapVoid(res: c_int) Error!void {
    if (res == 0)
        return errors.getLast();
}
