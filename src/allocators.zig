const std = @import("std");
const c = @import("physfs_c");

const errors = @import("errors.zig");

const Error = errors.Error;

const alloc_alignment = std.mem.Alignment.fromByteUnits(2 * @sizeOf(usize));
const header_size = alloc_alignment.forward(@sizeOf(usize));
const Block = []align(alloc_alignment.toByteUnits()) u8;

var configured_allocator: ?std.mem.Allocator = null;

fn totalSize(size: c.PHYSFS_uint64) ?usize {
    const n = std.math.cast(usize, size) orelse return null;
    return std.math.add(usize, n, header_size) catch null;
}

fn toUser(block: Block) *anyopaque {
    @as(*usize, @ptrCast(block.ptr)).* = block.len;
    return block.ptr + header_size;
}

fn fromUser(ptr: *anyopaque) Block {
    const base: [*]align(alloc_alignment.toByteUnits()) u8 = @alignCast(@as([*]u8, @ptrCast(ptr)) - header_size);
    return base[0..@as(*const usize, @ptrCast(base)).*];
}

fn physfsMalloc(size: c.PHYSFS_uint64) callconv(.c) ?*anyopaque {
    const allocator = configured_allocator orelse return null;
    const total = totalSize(size) orelse return null;
    const block = allocator.alignedAlloc(u8, alloc_alignment, total) catch return null;
    return toUser(block);
}

fn physfsRealloc(ptr: ?*anyopaque, size: c.PHYSFS_uint64) callconv(.c) ?*anyopaque {
    const p = ptr orelse return physfsMalloc(size);
    const allocator = configured_allocator orelse return null;
    const total = totalSize(size) orelse return null;
    const block = allocator.realloc(fromUser(p), total) catch return null;
    return toUser(block);
}

fn physfsFree(ptr: ?*anyopaque) callconv(.c) void {
    const p = ptr orelse return;
    const allocator = configured_allocator orelse return;
    allocator.free(fromUser(p));
}

pub fn setAllocator(allocator: ?std.mem.Allocator) Error!void {
    if (allocator == null) {
        if (c.PHYSFS_setAllocator(null) == 0) return errors.getLast();
        configured_allocator = null;
        return;
    }
    const physfs_alloc = c.PHYSFS_Allocator{
        .Init = null,
        .Deinit = null,
        .Malloc = &physfsMalloc,
        .Realloc = &physfsRealloc,
        .Free = &physfsFree,
    };
    if (c.PHYSFS_setAllocator(&physfs_alloc) == 0) return errors.getLast();
    configured_allocator = allocator;
}

pub fn getAllocator() ?std.mem.Allocator {
    return configured_allocator;
}
