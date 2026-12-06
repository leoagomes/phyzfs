const std = @import("std");
const c = @import("physfs_c");

pub fn swapSLE16(v: i16) i16 {
    return @intCast(c.PHYSFS_swapSLE16(@intCast(v)));
}

pub fn swapULE16(v: u16) u16 {
    return @intCast(c.PHYSFS_swapULE16(@intCast(v)));
}

pub fn swapSLE32(v: i32) i32 {
    return @intCast(c.PHYSFS_swapSLE32(@intCast(v)));
}

pub fn swapULE32(v: u32) u32 {
    return @intCast(c.PHYSFS_swapULE32(@intCast(v)));
}

pub fn swapSLE64(v: i64) i64 {
    return @intCast(c.PHYSFS_swapSLE64(@intCast(v)));
}

pub fn swapULE64(v: u64) u64 {
    return @intCast(c.PHYSFS_swapULE64(@intCast(v)));
}

pub fn swapSBE16(v: i16) i16 {
    return @intCast(c.PHYSFS_swapSBE16(@intCast(v)));
}

pub fn swapUBE16(v: u16) u16 {
    return @intCast(c.PHYSFS_swapUBE16(@intCast(v)));
}

pub fn swapSBE32(v: i32) i32 {
    return @intCast(c.PHYSFS_swapSBE32(@intCast(v)));
}

pub fn swapUBE32(v: u32) u32 {
    return @intCast(c.PHYSFS_swapUBE32(@intCast(v)));
}

pub fn swapSBE64(v: i64) i64 {
    return @intCast(c.PHYSFS_swapSBE64(@intCast(v)));
}

pub fn swapUBE64(v: u64) u64 {
    return @intCast(c.PHYSFS_swapUBE64(@intCast(v)));
}
