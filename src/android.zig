const c = @import("physfs_c");

const errors = @import("errors.zig");
const Error = errors.Error;

pub const Init = struct {
    jnienv: *anyopaque,
    context: *anyopaque,
};

pub fn init(args: Init) Error!void {
    const physfs_args = c.PHYSFS_AndroidInit{
        .jnienv = args.jnienv,
        .context = args.context,
    };
    if (c.PHYSFS_isInit() != 0)
        return Error.IsInitialized;
    if (c.PHYSFS_init(@ptrCast(&physfs_args)) == 0)
        return errors.getLast();
}
