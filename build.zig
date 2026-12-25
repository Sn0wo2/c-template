const std = @import("std");

const c_flags = [_][]const u8{ "-std=c23", "-Wall", "-Wextra", "-Wpedantic", "-Werror" };
const c_files = [_][]const u8{ "src/greeting.h", "src/greeting.c", "src/main.c", "test/greeting_test.c" };

pub fn build(b: *std.Build) void {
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
    run.step.dependOn(b.getInstallStep());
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

    const fmt = b.step("fmt", "Format source files");
    fmt.dependOn(&b.addFmt(.{ .paths = &zig_files }).step);
    fmt.dependOn(clangFormat(b, &.{"-i"}));

    const lint = b.step("lint", "Check source formatting");
    lint.dependOn(&b.addFmt(.{ .paths = &zig_files, .check = true }).step);
    lint.dependOn(clangFormat(b, &.{ "--dry-run", "--Werror" }));
}

fn clangFormat(b: *std.Build, args: []const []const u8) *std.Build.Step {
    const run = b.addSystemCommand(&.{"clang-format"});
    run.addArgs(args);
    for (c_files) |file| run.addFileArg(b.path(file));
    return &run.step;
}
