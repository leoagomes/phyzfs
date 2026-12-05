const std = @import("std");

pub fn build(b: *std.Build) void {
    // Default target and optimize.
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Build options.
    const linkage = b.option(
        std.builtin.LinkMode,
        "preferred_linkage",
        "Prefer building statically or dynamically linked libraries. (default: static)",
    ) orelse .static;
    const strip = b.option(
        bool,
        "strip",
        "Strip debug symbols. (default: varies)",
    );
    const sanitize_c = b.option(
        std.zig.SanitizeC,
        "sanitize_c",
        "Detect C undefined behavior. (default: varies)",
    );
    const pic = b.option(
        bool,
        "pic",
        "Produce position-independent code. (default: varies)",
    );
    const lto = b.option(
        std.zig.LtoMode,
        "lto",
        "Perform link-time optimization. (default: varies)",
    );

    // archiver options
    const archive_zip = b.option(
        bool,
        "archive_zip",
        "Enable ZIP support. (default: true)",
    ) orelse true;
    const archive_7z = b.option(
        bool,
        "archive_7z",
        "Enable 7zip support. (default: true)",
    ) orelse true;
    const archive_grp = b.option(
        bool,
        "archive_grp",
        "Enable Build Engine GRP support. (default: true)",
    ) orelse true;
    const archive_wad = b.option(
        bool,
        "archive_wad",
        "Enable Doom WAD support. (default: true)",
    ) orelse true;
    const archive_hog = b.option(
        bool,
        "archive_hog",
        "Enable Descent I/II HOG support. (default: true)",
    ) orelse true;
    const archive_mvl = b.option(
        bool,
        "archive_mvl",
        "Enable Descent I/II MVL support. (default: true)",
    ) orelse true;
    const archive_qpak = b.option(
        bool,
        "archive_qpak",
        "Enable Quake I/II QPAK support. (default: true)",
    ) orelse true;
    const archive_slb = b.option(
        bool,
        "archive_slb",
        "Enable I-War / Independence War SLB support. (default: true)",
    ) orelse true;
    const archive_iso9660 = b.option(
        bool,
        "archive_iso9660",
        "Enable ISO9660 support. (default: true)",
    ) orelse true;
    const archive_vdf = b.option(
        bool,
        "archive_vdf",
        "Enable Gothic I/II VDF archive support. (default: true)",
    ) orelse true;

    const physfs_dep = b.dependency("physfs", .{});
    const physfs_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .strip = strip,
        .sanitize_c = sanitize_c,
        .pic = pic,
    });
    const physfs_lib = b.addLibrary(.{
        .linkage = linkage,
        .name = "physfs",
        .root_module = physfs_mod,
        .version = .{
            .major = 3,
            .minor = 2,
            .patch = 0,
        },
    });
    physfs_lib.lto = lto;
    physfs_lib.installHeader(
        physfs_dep.path("src/physfs.h"),
        "physfs.h",
    );
    const apple = target.result.os.tag.isDarwin();
    const haiku = target.result.os.tag == .haiku;
    const windows = target.result.os.tag == .windows;
    // Source files.
    physfs_mod.addCSourceFiles(.{
        .root = physfs_dep.path("src"),
        .files = &.{
            "physfs.c",
            "physfs_byteorder.c",
            "physfs_unicode.c",
            "physfs_platform_posix.c",
            "physfs_platform_unix.c",
            "physfs_platform_windows.c",
            "physfs_platform_os2.c",
            "physfs_platform_qnx.c",
            "physfs_platform_android.c",
            "physfs_archiver_dir.c",
            "physfs_archiver_unpacked.c",
            "physfs_archiver_grp.c",
            "physfs_archiver_hog.c",
            "physfs_archiver_7z.c",
            "physfs_archiver_mvl.c",
            "physfs_archiver_qpak.c",
            "physfs_archiver_wad.c",
            "physfs_archiver_zip.c",
            "physfs_archiver_slb.c",
            "physfs_archiver_iso9660.c",
            "physfs_archiver_vdf.c",
        },
    });
    if (apple) {
        physfs_mod.addCSourceFile(.{
            .file = physfs_dep.path("src/physfs_platform_apple.m"),
        });
        physfs_mod.linkFramework("IOKit", .{});
        physfs_mod.linkFramework("Foundation", .{});
    }
    if (haiku) {
        physfs_mod.addCSourceFile(.{
            .file = physfs_dep.path("src/physfs_platform_haiku.cpp"),
        });
        physfs_mod.linkSystemLibrary("be", .{});
        physfs_mod.linkSystemLibrary("root", .{});
        physfs_mod.link_libcpp = true;
    }
    if (windows) {
        physfs_mod.linkSystemLibrary("user32", .{});
        physfs_mod.linkSystemLibrary("shell32", .{});
        physfs_mod.linkSystemLibrary("advapi32", .{});
        // TODO: this is for WindowsPhone or WindowsStore
        // physfs_mod.addCSourceFile(.{
        //     .file = physfs_dep.path("src/physfs_platform_winrt.cpp"),
        // });
    }
    const physfs_h = b.addTranslateC(.{
        .root_source_file = physfs_dep.path("src/physfs.h"),
        .target = target,
        .optimize = optimize,
    });
    const c_mod = physfs_h.createModule();
    c_mod.linkLibrary(physfs_lib);

    // Add archiver flags.
    {
        if (!archive_zip)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_ZIP", "0");
        if (!archive_7z)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_7Z", "0");
        if (!archive_grp)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_GRP", "0");
        if (!archive_wad)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_WAD", "0");
        if (!archive_hog)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_HOG", "0");
        if (!archive_mvl)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_MVL", "0");
        if (!archive_qpak)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_QPAK", "0");
        if (!archive_slb)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_SLB", "0");
        if (!archive_iso9660)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_ISO9660", "0");
        if (!archive_vdf)
            physfs_mod.addCMacro("PHYSFS_SUPPORTS_VDF", "0");
    }
    if (linkage == .static) {
        physfs_mod.addCMacro("PHYSFS_STATIC", "");
    }
    b.installArtifact(physfs_lib);

    const mod = b.addModule("phyzfs", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "physfs_c", .module = c_mod },
        },
    });

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
}
