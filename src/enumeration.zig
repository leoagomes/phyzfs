const std = @import("std");
const c = @import("physfs_c");

const utils = @import("utils.zig");
const errors = @import("errors.zig");

const Error = errors.Error;

pub const CallbackResult = enum {
    failure,
    stop,
    ok,
};

pub fn Enumerator(comptime T: type) type {
    return struct {
        context: *T,
        callback: Callback,

        const Self = @This();

        const Callback = *const fn (data: *T, orig_dir: []const u8, fname: []const u8) CallbackResult;

        pub fn init(context: *T, callback: Callback) Self {
            return .{
                .context = context,
                .callback = callback,
            };
        }

        fn physfs_callback(
            ctx: ?*anyopaque,
            o: [*c]const u8,
            f: [*c]const u8,
        ) callconv(.c) c_int {
            if (ctx == null)
                return c.PHYSFS_ENUM_ERROR;
            const context: *Self = @ptrCast(@alignCast(ctx));
            const res = context.callback(
                context.context,
                utils.asConstSlice(o),
                utils.asConstSlice(f),
            );
            return switch (res) {
                .failure => c.PHYSFS_ENUM_ERROR,
                .ok => c.PHYSFS_ENUM_OK,
                .stop => c.PHYSFS_ENUM_STOP,
            };
        }

        pub fn enumerateZ(self: *Self, dir: [:0]const u8) Error!void {
            if (c.PHYSFS_enumerate(dir, physfs_callback, self) == 0)
                return errors.getLast();
        }

        pub fn enumerate(self: *Self, dir: []const u8) Error!void {
            const buf = utils.PathBuf{};
            const dirZ = try buf.readSlice(dir);
            return self.enumerateZ(dirZ);
        }
    };
}
