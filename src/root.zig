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

// TODO: supportedArchives
// TODO: freeList

pub fn getLastError() ?[]const u8 {
    const res = c.PHYSFS_getLastError();
    if (res == null) return null;
    return std.mem.span(res);
}

pub fn getDirSeparator() ?[]const u8 {
    const res = c.PHYSFS_getDirSeparator();
    if (res == null) return null;
    return std.mem.span(res);
}

pub fn permitSymbolicLinks(allow: bool) void {
    c.PHYSFS_permitSymbolicLinks(if (allow) 1 else 0);
}

// TODO: getCdRomDirs

pub fn getBaseDir() ?[]const u8 {
    const res = c.PHYSFS_getBaseDir();
    if (res == null) return null;
    return std.mem.span(res);
}

pub fn getUserDir() ?[]const u8 {
    const res = c.PHYSFS_getUserDir();
    if (res == null) return null;
    return std.mem.span(res);
}

pub fn getWriteDir() ?[]const u8 {
    const res = c.PHYSFS_getWriteDir();
    if (res == null) return null;
    return std.mem.span(res);
}

pub fn setWriteDir(new_dir: []const u8) Error!void {}

pub fn addToSearchPath(new_dir: []const u8, append: bool) Error!void {}

pub fn removeFromSearchPath(old_dir: []const u8) Error!void {}

// TODO: getSearchPath

pub fn setSaneConfig(
    organization: []const u8,
    app_name: []const u8,
    archive_ext: []const u8,
    include_cd_roms: bool,
    archives_first: bool,
) Error!void {}

pub fn mkdir(dir_name: []const u8) Error!void {}

pub fn delete(filename: []const u8) Error!void {}
