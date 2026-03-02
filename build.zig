const std = @import("std");

pub fn build(b: *std.Build) void {
    // const t = b.addSystemCommand(&[_][]const u8{
    //     "ping.exe",
    // });
    //
    // t.step.dependOn(b.getInstallStep());

    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "novater",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const raylib_dep = b.dependency("raylib_zig", .{
        .target = target,
        .optimize = optimize,
    });

    const raylib = raylib_dep.module("raylib"); // main raylib module
    const raygui = raylib_dep.module("raygui"); // raygui module
    const raylib_artifact = raylib_dep.artifact("raylib"); // raylib C library

    exe.root_module.linkLibrary(raylib_artifact);
    exe.root_module.addImport("raylib", raylib);
    exe.root_module.addImport("raygui", raygui);

    const lua_dep = b.dependency("zlua", .{
        .target = target,
        .optimize = optimize,
    });

    exe.root_module.addImport("zlua", lua_dep.module("zlua"));

    b.installArtifact(exe);

    b.installDirectory(.{
        .source_dir = b.path("game-source"),
        .install_dir = .bin,
        .install_subdir = "source",
    });

    const run_exe = b.addRunArtifact(exe);

    const run_step = b.step("run", "run the application");

    run_exe.setCwd(.{ .cwd_relative = b.getInstallPath(.bin, "") });

    run_step.dependOn(&run_exe.step);

    run_exe.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_exe.addArgs(args);
    }
}
