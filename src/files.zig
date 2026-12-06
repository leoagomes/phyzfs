const c = @import("physfs_c");

const errors = @import("errors.zig");
const utils = @import("utils.zig");

const Error = errors.Error;

pub const File = struct {
    handle: ?*c.PHYSFS_File,

    pub fn openWriteZ(filename: [:0]const u8) Error!File {
        const handle = c.PHYSFS_openWrite(filename.ptr);
        if (handle == null)
            return errors.getLast();
        return .{ .handle = handle };
    }
    pub fn openAppendZ(filename: [:0]const u8) Error!File {
        const handle = c.PHYSFS_openAppend(filename.ptr);
        if (handle == null)
            return errors.getLast();
        return .{ .handle = handle };
    }
    pub fn openReadZ(filename: [:0]const u8) Error!File {
        const handle = c.PHYSFS_openRead(filename.ptr);
        if (handle == null)
            return errors.getLast();
        return .{ .handle = handle };
    }

    pub fn openWrite(filename: []const u8) Error!File {
        const buf: [utils.max_path:0]u8 = undefined;
        const name = try utils.toZ(buf, filename);
        return openWriteZ(name);
    }
    pub fn openAppend(filename: []const u8) Error!File {
        const buf: [utils.max_path:0]u8 = undefined;
        const name = try utils.toZ(buf, filename);
        return openAppendZ(name);
    }
    pub fn openRead(filename: []const u8) Error!File {
        const buf: [utils.max_path:0]u8 = undefined;
        const name = try utils.toZ(buf, filename);
        return openReadZ(name);
    }

    pub fn close(self: *File) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_close(handle) == 0)
                return errors.getLast();
            self.handle = null;
            return;
        }
        return Error.FileClosed;
    }

    pub fn isEof(self: *File) Error!bool {
        if (self.handle) |handle| {
            return c.PHYSFS_eof(handle) != 0;
        }
        return Error.FileClosed;
    }

    pub fn tell(self: *File) Error!u64 {
        if (self.handle) |handle| {
            const pos = c.PHYSFS_tell(handle);
            if (pos < 0)
                return errors.getLast();
            return @as(u64, @intCast(pos));
        }
        return Error.FileClosed;
    }

    pub fn seek(self: *File, pos: u64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_seek(handle, @intCast(pos)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }

    pub fn length(self: *File) Error!void {
        if (self.handle) |handle| {
            const l = c.PHYSFS_fileLength(handle);
            if (l < 0)
                return errors.getLast();
            return @as(u64, @intCast(l));
        }
        return Error.FileClosed;
    }

    pub fn setBuffer(self: *File, size: u64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_setBuffer(handle, @intCast(size)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }

    pub fn flush(self: *File) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_flush(handle) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }

    pub fn mount(
        self: *File,
        new_dir: []const u8,
        mount_point: []const u8,
        append: bool,
    ) Error!void {
        const new_dir_buf: [utils.max_path:0]u8 = undefined;
        const mount_point_buf: [utils.max_path:0]u8 = undefined;
        const new_dir_Z = try utils.toZ(
            new_dir_buf,
            new_dir,
        );
        const mount_point_Z = try utils.toZ(
            mount_point_buf,
            mount_point,
        );
        return self.mountZ(
            new_dir_Z,
            mount_point_Z,
            append,
        );
    }

    pub fn mountZ(
        self: *File,
        new_dir: [:0]const u8,
        mount_point: [:0]const u8,
        append: bool,
    ) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_mountHandle(
                handle,
                new_dir,
                mount_point,
                if (append) 1 else 0,
            ) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }

    // Readers
    pub fn readBytes(self: *File, buf: []u8) Error!u64 {
        if (self.handle) |handle| {
            const r = c.PHYSFS_readBytes(
                handle,
                @ptrCast(buf.ptr),
                @intCast(buf.len),
            );
            if (r < 0)
                return errors.getLast();
            return @as(u64, @intCast(r));
        }
        return Error.FileClosed;
    }

    pub fn readExtern(self: *File, comptime T: type, buf: []T) Error!u64 {
        if (self.handle) |handle| {
            const r = c.PHYSFS_read(
                handle,
                @intCast(buf.ptr),
                @sizeOf(T),
                buf.len,
            );
            if (r < 0)
                return errors.getLast();
            return @as(u64, @intCast(r));
        }
        return Error.FileClosed;
    }

    // Numeric readers
    pub fn readSLE16(self: *File) Error!i16 {
        if (self.handle) |handle| {
            var v: i16 = undefined;
            if (c.PHYSFS_readSLE16(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readSLE32(self: *File) Error!i32 {
        if (self.handle) |handle| {
            var v: i32 = undefined;
            if (c.PHYSFS_readSLE32(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readSLE64(self: *File) Error!i64 {
        if (self.handle) |handle| {
            var v: i64 = undefined;
            if (c.PHYSFS_readSLE64(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readULE16(self: *File) Error!u16 {
        if (self.handle) |handle| {
            var v: u16 = undefined;
            if (c.PHYSFS_readULE16(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readULE32(self: *File) Error!u32 {
        if (self.handle) |handle| {
            var v: u32 = undefined;
            if (c.PHYSFS_readULE32(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readULE64(self: *File) Error!u64 {
        if (self.handle) |handle| {
            var v: u64 = undefined;
            if (c.PHYSFS_readULE64(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readSBE16(self: *File) Error!i16 {
        if (self.handle) |handle| {
            var v: i16 = undefined;
            if (c.PHYSFS_readSBE16(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readSBE32(self: *File) Error!i32 {
        if (self.handle) |handle| {
            var v: i32 = undefined;
            if (c.PHYSFS_readSBE32(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readSBE64(self: *File) Error!i64 {
        if (self.handle) |handle| {
            var v: i64 = undefined;
            if (c.PHYSFS_readSBE64(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readUBE16(self: *File) Error!u16 {
        if (self.handle) |handle| {
            var v: u16 = undefined;
            if (c.PHYSFS_readUBE16(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readUBE32(self: *File) Error!u32 {
        if (self.handle) |handle| {
            var v: u32 = undefined;
            if (c.PHYSFS_readUBE32(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }
    pub fn readUBE64(self: *File) Error!u64 {
        if (self.handle) |handle| {
            var v: u64 = undefined;
            if (c.PHYSFS_readUBE64(handle, &v) == 0)
                return errors.getLast();
            return v;
        }
        return Error.FileClosed;
    }

    // Writers
    pub fn writeBytes(self: *File, buf: []u8) Error!u64 {
        if (self.handle) |handle| {
            const w = c.PHYSFS_writeBytes(
                handle,
                @ptrCast(buf.ptr),
                @intCast(buf.len),
            );
            if (w < 0)
                return errors.getLast();
            return @as(u64, @intCast(w));
        }
        return Error.FileClosed;
    }

    pub fn writeExtern(self: *File, comptime T: type, buf: []const T) Error!u64 {
        if (self.handle) |handle| {
            const w = c.PHYSFS_write(
                handle,
                @ptrCast(buf.ptr),
                @sizeOf(T),
                buf.len,
            );
            if (w < 0)
                return errors.getLast();
            return @as(u64, @intCast(w));
        }
        return Error.FileClosed;
    }

    // Numeric writers
    pub fn writeSLE16(self: *File, v: i16) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSLE16(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeSLE32(self: *File, v: i32) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSLE32(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeSLE64(self: *File, v: i64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSLE64(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeULE16(self: *File, v: u32) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeULE16(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeULE32(self: *File, v: u16) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeULE32(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeULE64(self: *File, v: u64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeULE64(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeSBE16(self: *File, v: i16) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSBE16(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeSBE32(self: *File, v: i32) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSBE32(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeSBE64(self: *File, v: i64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeSBE64(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeUBE16(self: *File, v: u16) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeUBE16(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeUBE32(self: *File, v: u32) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeUBE32(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
    pub fn writeUBE64(self: *File, v: u64) Error!void {
        if (self.handle) |handle| {
            if (c.PHYSFS_writeUBE64(handle, @intCast(v)) == 0)
                return errors.getLast();
            return;
        }
        return Error.FileClosed;
    }
};
