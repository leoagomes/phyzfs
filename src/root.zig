const std = @import("std");
const builtin = @import("builtin");
pub const c = @import("physfs_c");

const errors = @import("errors.zig");
const version = @import("version.zig");
const allocators = @import("allocators.zig");
const utils = @import("utils.zig");
const files = @import("files.zig");
const enumeration = @import("enumeration.zig");
const archives = @import("archives.zig");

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

const PathBuf = utils.PathBuf;

pub fn isInit() bool {
    return c.PHYSFS_isInit() != 0;
}

pub fn initArgv0(argv0: ?[:0]const u8) Error!void {
    if (isInit())
        return Error.IsInitialized;
    const a0 =
        if (argv0) |arg| arg.ptr else null;
    return utils.wrapVoid(c.PHYSFS_init(a0));
}

pub fn deinit() Error!void {
    if (!isInit())
        return Error.NotInitialized;
    return utils.wrapVoid(c.PHYSFS_deinit());
}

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

pub fn setWriteDirZ(new_dir: [:0]const u8) Error!void {
    return utils.wrapVoid(c.PHYSFS_setWriteDir(new_dir));
}

pub fn setWriteDir(new_dir: []const u8) Error!void {
    const buf = PathBuf{};
    const new_dirZ = try buf.readSlice(new_dir);
    return setWriteDirZ(new_dirZ);
}

pub const AddMode = enum { prepend, append };
fn addModeToAppendFlag(mode: AddMode) c_int {
    return switch (mode) {
        .prepend => 0,
        .append => 1,
    };
}

pub fn addToSearchPathZ(new_dir: [:0]const u8, mode: AddMode) Error!void {
    return utils.wrapVoid(c.PHYSFS_addToSearchPath(
        new_dir,
        addModeToAppendFlag(mode),
    ));
}

pub fn addToSearchPath(new_dir: []const u8, mode: AddMode) Error!void {
    const buf = PathBuf{};
    const new_dirZ = try buf.readSlice(new_dir);
    return addToSearchPathZ(new_dirZ, mode);
}

pub fn removeFromSearchPathZ(old_dir: [:0]const u8) Error!void {
    return utils.wrapVoid(c.PHYSFS_removeFromSearchPath(old_dir));
}

pub fn removeFromSearchPath(old_dir: []const u8) Error!void {
    const buf = PathBuf{};
    const old_dirZ = try buf.readSlice(old_dir);
    return removeFromSearchPathZ(old_dirZ);
}

// TODO: getSearchPath

pub fn setSaneConfigZ(
    organization: [:0]const u8,
    app_name: [:0]const u8,
    archive_ext: [:0]const u8,
    include_cd_roms: bool,
    archives_first: bool,
) Error!void {
    return utils.wrapVoid(c.PHYSFS_setSaneConfig(
        organization,
        app_name,
        archive_ext,
        if (include_cd_roms) 1 else 0,
        if (archives_first) 1 else 0,
    ));
}

pub fn setSaneConfig(
    organization: []const u8,
    app_name: []const u8,
    archive_ext: []const u8,
    include_cd_roms: bool,
    archives_first: bool,
) Error!void {
    const organization_buf = PathBuf{};
    const app_name_buf = PathBuf{};
    const archive_ext_buf = PathBuf{};

    const organizationZ = try organization_buf.readSlice(organization);
    const app_nameZ = try app_name_buf.readSlice(app_name);
    const archive_extZ = try archive_ext_buf.readSlice(archive_ext);

    return setSaneConfigZ(
        organizationZ,
        app_nameZ,
        archive_extZ,
        include_cd_roms,
        archives_first,
    );
}

pub fn mkdirZ(dir_name: [:0]const u8) Error!void {
    return utils.wrapVoid(c.PHYSFS_mkdir(dir_name));
}

pub fn mkdir(dir_name: []const u8) Error!void {
    const buf = PathBuf{};
    const dir_nameZ = try buf.readSlice(dir_name);
    return mkdirZ(dir_nameZ);
}

pub fn deleteZ(path: [:0]const u8) Error!void {
    return utils.wrapVoid(c.PHYSFS_delete(path));
}

pub fn delete(path: []const u8) Error!void {
    const buf = PathBuf{};
    const pathZ = try buf.readSlice(path);
    return deleteZ(pathZ);
}

pub fn getRealDir(filename: []const u8) Error!void {}

pub fn existsZ(path: [:0]const u8) bool {
    return c.PHYSFS_exists(path) != 0;
}

pub fn exists(path: []const u8) !bool {
    const buf = PathBuf{};
    const pathZ = try buf.readSlice(path);
    return existsZ(pathZ);
}

pub fn isDirectoryZ(path: [:0]const u8) bool {
    return c.PHYSFS_isDirectory(path) != 0;
}

pub fn isDirectory(path: []const u8) !bool {
    const buf = PathBuf{};
    const pathZ = try buf.readSlice(path);
    return isDirectoryZ(pathZ);
}

pub fn isSymbolicLinkZ(path: [:0]const u8) bool {
    return c.PHYSFS_isSymbolicLink(path) != 0;
}

pub fn isSymbolicLink(path: []const u8) !bool {
    const buf = PathBuf{};
    const pathZ = try buf.readSlice(path);
    return isSymbolicLinkZ(pathZ);
}

pub fn getLastModTimeZ(filename: [:0]const u8) Error!u64 {
    const mod_time = c.PHYSFS_getLastModTime(filename);
    if (mod_time < 0)
        return errors.getLast();
    return @as(u64, @intCast(mod_time));
}

pub fn getLastModTime(filename: []const u8) Error!u64 {
    const buf = PathBuf{};
    const filenameZ = try buf.readSlice(filename);
    return getLastModTimeZ(filenameZ);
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

pub fn statZ(filename: [:0]const u8) Error!Stat {
    var s: c.PHYSFS_Stat = undefined;
    if (c.PHYSFS_stat(filename, &s) == 0)
        return errors.getLast();
    const file_type: FileType = switch (s.filetype) {
        c.PHYSFS_FILETYPE_DIRECTORY => .directory,
        c.PHYSFS_FILETYPE_REGULAR => .regular,
        c.PHYSFS_FILETYPE_SYMLINK => .symlink,
        c.PHYSFS_FILETYPE_OTHER => .other,
    };
    return Stat{
        .access_time = s.accesstime,
        .create_time = s.createtime,
        .file_type = file_type,
        .mod_time = s.modtime,
        .read_only = s.readonly != 0,
        .size = s.filesize,
    };
}

pub fn stat(filename: []const u8) Error!Stat {}

pub fn mountMemory(buf: []const u8) void {}

pub fn setRoot(archive: []const u8, subdir: []const u8) Error!void {}
