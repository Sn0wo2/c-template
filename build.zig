const std = @import("std");

pub fn build(b: *std.Build) void {
    const c_flags = [_][]const u8{
        "-std=c23",
        "-Wall",
        "-Wextra",
        "-Wpedantic",
        "-Werror",
        "-Wcast-align",
        "-Wcast-qual",
        "-Wcomma",
        "-Wconditional-uninitialized",
        "-Wconversion",
        "-Wformat=2",
        "-Wimplicit-fallthrough",
        "-Wmissing-prototypes",
        "-Wmissing-variable-declarations",
        "-Wshadow",
        "-Wundef",
        "-Wunreachable-code",
    };
    const c_files = [_][]const u8{ "src/greeting.h", "src/greeting.c", "src/main.c", "test/greeting_test.c" };

    const module: std.Build.Module.CreateOptions = .{
        .target = b.standardTargetOptions(.{}),
        .optimize = b.standardOptimizeOption(.{}),
        .link_libc = true,
    };

    const exe = b.addExecutable(.{ .name = "c-template", .root_module = b.createModule(module) });
    exe.root_module.addCSourceFiles(.{
        .files = &.{ "src/greeting.c", "src/main.c" },
        .flags = &c_flags,
    });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    run.addPassthruArgs();
    b.step("run", "Run the app").dependOn(&run.step);

    const tests = b.addExecutable(.{ .name = "greeting_test", .root_module = b.createModule(module) });
    tests.root_module.addIncludePath(b.path("src"));
    tests.root_module.addCSourceFiles(.{
        .files = &.{ "src/greeting.c", "test/greeting_test.c" },
        .flags = &c_flags,
    });
    b.step("test", "Run tests").dependOn(&b.addRunArtifact(tests).step);

    const zig_files = [_]std.Build.LazyPath{ b.path("build.zig"), b.path("build.zig.zon") };

    for ([_]bool{ false, true }) |check| {
        const step = if (check)
            b.step("lint", "Check source formatting")
        else
            b.step("fmt", "Format source files");
        const format = b.addSystemCommand(&.{"clang-format"});
        format.addArgs(if (check) &.{ "--dry-run", "--Werror" } else &.{"-i"});
        for (c_files) |file| format.addFileArg(b.path(file));
        step.dependOn(&format.step);
        step.dependOn(&b.addFmt(.{ .paths = &zig_files, .check = check }).step);
    }
}
