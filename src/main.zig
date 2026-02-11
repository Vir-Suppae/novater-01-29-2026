const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");
const zlua = @import("zlua");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    rl.setConfigFlags(.{ .window_resizable = true });
    rl.initWindow(512, 512, "Novater [2026]");
    defer rl.closeWindow();

    var cam: rl.Camera2D = .{
        .target = .{ .x = 0, .y = 0 },
        .offset = .{ .x = @floatFromInt(rl.getScreenWidth()), .y = @floatFromInt(rl.getScreenHeight()) },
        .rotation = 0,
        .zoom = 1,
    };

    var lua = try zlua.Lua.init(allocator);
    defer lua.deinit();

    lua.openLibs();

    lua.doFile("assets/q.lua") catch |err| {
        const msg = lua.toString(-1) catch "unknown error";
        std.debug.print("Lua error: {s}\n", .{msg});
        return err;
    };

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        cam.begin();
        defer cam.end();

        rl.clearBackground(.sky_blue);
    }
}
