const std = @import("std");
pub const c = @import("physfs_c");

pub const errors = @import("errors.zig");
pub const version = @import("version.zig");
pub const allocators = @import("allocators.zig");

pub const Error = errors.Error;

pub const Version = version.Version;
pub const getLinkedVersion = Version.linkedVersion;

pub const setAllocator = allocators.setAllocator;

pub fn init(argv0: ?[*:0]const u8) Error!void {
    if (c.PHYSFS_isInit() != 0)
        return Error.IsInitialized;
    if (c.PHYSFS_init(argv0) != 0)
        return;
    return errors.getLast();
}

pub fn deinit() Error!void {
    if (c.PHYSFS_isInit() == 0)
        return Error.NotInitialized;
    if (c.PHYSFS_deinit() != 0)
        return;
    return errors.getLast();
}

pub fn getLastError() ?[]const u8 {
    const res = c.PHYSFS_getLastError();
    if (res == null) return null;
}
