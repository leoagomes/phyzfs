const c = @import("physfs_c");

pub const Version = struct {
    major: u8,
    minor: u8,
    patch: u8,

    pub fn linkedVersion() Version {
        var v: c.PHYSFS_Version = undefined;
        c.PHYSFS_getLinkedVersion(&v);
        return .{
            .major = v.major,
            .minor = v.minor,
            .patch = v.patch,
        };
    }
};

pub const getLinkedVersion = Version.linkedVersion;
