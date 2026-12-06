const std = @import("std");
const builtin = @import("builtin");
pub const c = @import("physfs_c");

const errors = @import("errors.zig");
const version = @import("version.zig");
const allocators = @import("allocators.zig");
const utils = @import("utils.zig");
const files = @import("files.zig");
const enumeration = @import("enumeration.zig");
const lifetime = @import("lifetime.zig");

pub const byteorder = @import("byteorder.zig");
pub const text = @import("text.zig");

pub const Error = errors.Error;

pub const Version = version.Version;
pub const getLinkedVersion = Version.linkedVersion;

pub const File = files.File;

pub const setAllocator = allocators.setAllocator;
pub const getAllocator = allocators.getAllocator;

pub const Enumerator = enumeration.Enumerator;
pub const EnumeratorCallbackResult = enumeration.CallbackResult;

pub const android = if (builtin.abi.isAndroid()) @import("android.zig") else struct {};

pub fn initArgv0(argv0: ?[:0]const u8) Error!void {
    if (c.PHYSFS_isInit() != 0)
        return Error.IsInitialized;
    const a0 =
        if (argv0) |arg| arg.ptr else null;
    if (c.PHYSFS_init(a0) != 0)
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
    return utils.asConstSlice(c.PHYSFS_getLastError());
}

pub fn getDirSeparator() ?[]const u8 {
    return utils.asConstSlice(c.PHYSFS_getDirSeparator());
}

pub fn permitSymbolicLinks(allow: bool) void {
    c.PHYSFS_permitSymbolicLinks(if (allow) 1 else 0);
}

// TODO: getCdRomDirs

pub fn getBaseDir() ?[]const u8 {
    return utils.asConstSlice(c.PHYSFS_getBaseDir());
}

pub fn getUserDir() ?[]const u8 {
    return utils.asConstSlice(c.PHYSFS_getUserDir());
}

pub fn getWriteDir() ?[]const u8 {
    return utils.asConstSlice(c.PHYSFS_getWriteDir());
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

pub fn getRealDir(filename: []const u8) Error!void {}

pub fn exists(filename: []const u8) Error!void {}

pub fn isDirectory(filename: []const u8) Error!void {}

pub fn isSymbolicLink(filename: []const u8) Error!void {}

pub fn getLastModTime(filename: []const u8) Error!void {}

pub fn isInit() bool {
    return c.PHYSFS_isInit() != 0;
}

pub fn symbolicLinksPermitted() bool {
    return c.PHYSFS_symbolicLinksPermitted() != 0;
}

pub fn mount() Error!void {}

pub fn getMountPoint() Error!void {}

pub fn unmount() Error!void {}

const FileType = enum {
    regular,
    directory,
    symlink,
    other,
};

const Stat = struct {
    size: i64,
    mod_time: i64,
    create_time: i64,
    access_time: i64,
    file_type: FileType,
    read_only: bool,
};

pub fn stat(filename: []const u8) Error!Stat {}

pub fn mountMemory(buf: []const u8) void {}
