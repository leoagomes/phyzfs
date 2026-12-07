const c = @import("physfs_c");

pub fn utf8FromUcs4(src: [:0]const u32, dst: []u8) void {
    c.PHYSFS_utf8FromUcs4(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len),
    );
}

pub fn utf8ToUcs4(src: [:0]const u8, dst: []u32) void {
    c.PHYSFS_utf8ToUcs4(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len * @sizeOf(u32)),
    );
}

pub fn utf8FromUcs2(src: [:0]const u16, dst: []u8) void {
    c.PHYSFS_utf8FromUcs2(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len),
    );
}

pub fn utf8ToUcs2(src: [:0]const u8, dst: []u16) void {
    c.PHYSFS_utf8ToUcs2(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len * @sizeOf(u16)),
    );
}

pub fn utf8FromLatin1(src: [:0]const u8, dst: []u8) void {
    c.PHYSFS_utf8FromLatin1(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len),
    );
}

pub fn utf8FromUtf16(src: [:0]const u16, dst: []u8) void {
    c.PHYSFS_utf8FromUtf16(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len),
    );
}

pub fn utf8ToUtf16(src: [:0]const u8, dst: []u16) void {
    c.PHYSFS_utf8ToUtf16(
        @ptrCast(src.ptr),
        @ptrCast(dst.ptr),
        @intCast(dst.len * @sizeOf(u16)),
    );
}

pub fn caseFold(from: u32, to: *[3]u32) []u32 {
    const count = c.PHYSFS_caseFold(
        @intCast(from),
        @ptrCast(to.ptr),
    );
    return to.*[0..count];
}

pub fn utf8stricmp(a: [:0]const u8, b: [:0]const u8) i32 {
    return c.PHYSFS_utf8stricmp(@ptrCast(a.ptr), @ptrCast(b.ptr));
}

pub fn utf16stricmp(a: [:0]const u16, b: [:0]const u16) i32 {
    return c.PHYSFS_utf16stricmp(@ptrCast(a.ptr), @ptrCast(b.ptr));
}

pub fn ucs4stricmp(a: [:0]const u32, b: [:0]const u32) i32 {
    return c.PHYSFS_ucs4stricmp(@ptrCast(a.ptr), @ptrCast(b.ptr));
}
