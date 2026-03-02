const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");
const zlua = @import("zlua");

fn windowSetup() void {
    rl.setConfigFlags(.{
        .window_resizable = true,
    });
    rl.setTraceLogLevel(.err);
    rl.initWindow(512, 512, "Novater [2026]");
}

fn initLua(allocator: std.mem.Allocator) !*zlua.Lua {
    var lua = try zlua.Lua.init(allocator);
    lua.openLibs();
    return lua;
}

fn createDefualtCamera() rl.Camera2D {
    return .{
        .target = .{ .x = 0, .y = 0 },
        .offset = .{ .x = @as(f32, @floatFromInt(rl.getScreenWidth())) / 2, .y = @as(f32, @floatFromInt(rl.getScreenHeight())) / 2 },
        .rotation = 0,
        .zoom = 1,
    };
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    windowSetup();
    defer rl.closeWindow();

    var default_cam = createDefualtCamera();

    var lua = try initLua(allocator);
    defer lua.deinit();

    lua.doFile("source/main.lua") catch |err| {
        const msg = lua.toString(-1) catch "unknown error";
        std.debug.print("Lua error: {s}\n", .{msg});
        return err;
    };

    if (lua.getTop() == 0 or !lua.isTable(-1)) {
        std.debug.print("please return a lua table\n", .{});
    } else {
        std.debug.print("returned lua table!\n", .{});
        _ = lua.getField(-1, "background");
        if (!lua.isNil(-1)) {
            if (!lua.isInteger(-1)) {
                std.debug.print("please return an integer", .{});
            }
        } else {
            std.debug.print("oh no!\n", .{});
        }
    }

    while (!rl.windowShouldClose()) {
        default_cam.offset = .{ .x = @as(f32, @floatFromInt(rl.getScreenWidth())) / 2, .y = @as(f32, @floatFromInt(rl.getScreenHeight())) / 2 };

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.sky_blue);

        default_cam.begin();
        defer default_cam.end();

        rl.drawRectangle(0, 0, 10, 10, .black);
    }
}
