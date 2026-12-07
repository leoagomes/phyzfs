const std = @import("std");
const c = @import("physfs_c");

pub const ArchiveInfo = struct {
    extension: [:0]const u8,
    description: [:0]const u8,
    author: [:0]const u8,
    url: [:0]const u8,
    supports_symlinks: bool,
};

/// Returns a Zig-ified PHYSFS_supportedArchiveTypes.
/// Result must be release with `alloc.free`.
pub fn supportedArchiveTypes(alloc: std.mem.Allocator) ![]ArchiveInfo {
    const native_types = c.PHYSFS_supportedArchiveTypes();
    var count: usize = 0;
    while (native_types[count] != null)
        count += 1;

    const types = try alloc.alloc(ArchiveInfo, count);
    errdefer alloc.free(types);

    for (types, 0..) |*t, i| {
        const nt = native_types[i];
        t.extension = std.mem.span(nt.*.extension);
        t.description = std.mem.span(nt.*.description);
        t.author = std.mem.span(nt.*.author);
        t.url = std.mem.span(nt.*.url);
        t.supports_symlinks = nt.*.supportsSymlinks != 0;
    }

    return types;
}
