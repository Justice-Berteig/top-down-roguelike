const std = @import("std");

const rl = @import("raylib");

const pathForTexture = @import("resources.zig").pathForTexture;
const Texture = @import("resources.zig").Texture;


const cameraScale: f32 = 5;

const Player = struct{
    x: f32,
    y: f32,
};


const UnalignedRect = struct{
    p1: rl.Vector2,
    p2: rl.Vector2,
    p3: rl.Vector2,
    p4: rl.Vector2,
};


fn vecAdd(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x + v2.x, v1.y + v2.y);
}

fn vecSub(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x - v2.x, v1.y - v2.y);
}


fn moveUnalignedRectangle(rect: *UnalignedRect, movement: rl.Vector2) void {
    rect.p1 = vecAdd(rect.p1, movement);
    rect.p2 = vecAdd(rect.p2, movement);
    rect.p3 = vecAdd(rect.p3, movement);
    rect.p4 = vecAdd(rect.p4, movement);
}


fn rotateUnalignedRectangle(rect: *UnalignedRect, rotation: f32) void {
    // Find center of rectangle.
    const center: rl.Vector2 = rl.Vector2.init(
        (rect.p1.x + rect.p3.x) / 2,
        (rect.p1.y + rect.p3.y) / 2,
    );

    // Rotate each point around center.
    var points: [4]rl.Vector2 = [4]rl.Vector2{
        vecSub(rect.p1, center),
        vecSub(rect.p2, center),
        vecSub(rect.p3, center),
        vecSub(rect.p4, center),
    };
    for(&points) |*point| {
        const lengthFromOrigin: f32 = std.math.sqrt(std.math.pow(f32, point.x, 2) + std.math.pow(f32, point.y, 2));
        var angle: f32 = std.math.asin(point.y / lengthFromOrigin);
        if(point.x < 0) {
            angle = std.math.pi - angle;
        }
        point.x = std.math.cos(angle + rotation) * lengthFromOrigin;
        point.y = std.math.sin(angle + rotation) * lengthFromOrigin;
    }

    rect.p1 = vecAdd(points[0], center);
    rect.p2 = vecAdd(points[1], center);
    rect.p3 = vecAdd(points[2], center);
    rect.p4 = vecAdd(points[3], center);
}


pub fn main() !void {
    const screenWidth  = 700;
    const screenHeight = 700;

    rl.initWindow(screenWidth, screenHeight, "Top Down Roguelike");
    defer rl.closeWindow();

    rl.setTargetFPS(60);
    rl.hideCursor();

    std.debug.print("Enum value: {}", .{@intFromEnum(Texture.cursor)});


    var player: Player = Player{ .x = 10, .y = 10 };
    const playerTexture: rl.Texture2D = rl.loadTexture(pathForTexture(Texture.lil_guy)) catch unreachable;
    defer rl.unloadTexture(playerTexture);

    const cursorTexture: rl.Texture2D = rl.loadTexture(pathForTexture(Texture.cursor)) catch unreachable;
    defer rl.unloadTexture(cursorTexture);

    var unalignedRectangle: UnalignedRect = UnalignedRect{
        .p1 = rl.Vector2.init(200, 200),
        .p2 = rl.Vector2.init(300, 200),
        .p3 = rl.Vector2.init(300, 300),
        .p4 = rl.Vector2.init(200, 300),
    };


    while (!rl.windowShouldClose()) {
        tick(&player, &unalignedRectangle);
        draw(&player, &playerTexture, &cursorTexture, &unalignedRectangle);
    }
}


fn tick(player: *Player, unalignedRectangle: *UnalignedRect) void {
    if(rl.isKeyDown(rl.KeyboardKey.w)) player.y -= 2;
    if(rl.isKeyDown(rl.KeyboardKey.s)) player.y += 2;
    if(rl.isKeyDown(rl.KeyboardKey.a)) player.x -= 2;
    if(rl.isKeyDown(rl.KeyboardKey.d)) player.x += 2;

    if(rl.isKeyDown(rl.KeyboardKey.w)) moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(0, -5));
    if(rl.isKeyDown(rl.KeyboardKey.s)) moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(0, 5));
    if(rl.isKeyDown(rl.KeyboardKey.a)) moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(-5, 0));
    if(rl.isKeyDown(rl.KeyboardKey.d)) moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(5, 0));
 
    if(rl.isKeyDown(rl.KeyboardKey.q)) rotateUnalignedRectangle(unalignedRectangle, -0.1);
    if(rl.isKeyDown(rl.KeyboardKey.e)) rotateUnalignedRectangle(unalignedRectangle, 0.1);
}


fn draw(player: *Player, playerTexture: *const rl.Texture2D, cursorTexture: *const rl.Texture2D, unalignedRectangle: *UnalignedRect) void {
    rl.beginDrawing();
    defer rl.endDrawing();

    rl.clearBackground(.white);

    rl.drawTexturePro(
        playerTexture.*,
        rl.Rectangle.init(0, 0, 16, 16),
        rl.Rectangle.init(player.x * cameraScale, player.y * cameraScale, 16 * cameraScale, 16 * cameraScale),
        rl.Vector2.init(0, 0),
        0.0,
        rl.Color.white
    );

    rl.drawLineV(unalignedRectangle.p1, unalignedRectangle.p2, rl.Color.blue);
    rl.drawLineV(unalignedRectangle.p2, unalignedRectangle.p3, rl.Color.blue);
    rl.drawLineV(unalignedRectangle.p3, unalignedRectangle.p4, rl.Color.blue);
    rl.drawLineV(unalignedRectangle.p4, unalignedRectangle.p1, rl.Color.blue);
    const center: rl.Vector2 = rl.Vector2.init(
        (unalignedRectangle.p1.x + unalignedRectangle.p3.x) / 2,
        (unalignedRectangle.p1.y + unalignedRectangle.p3.y) / 2,
    );
    rl.drawRectangle(@round(center.x), @round(center.y), 1, 1, rl.Color.red);

    const mousePos: rl.Vector2 = rl.getMousePosition();
    const cursorPos: rl.Vector2 = rl.Vector2.init(
        mousePos.x - (@as(f32, @floatFromInt(@divTrunc(cursorTexture.width , 2))) * cameraScale),
        mousePos.y - (@as(f32, @floatFromInt(@divTrunc(cursorTexture.height, 2))) * cameraScale)
    );
    rl.drawRectangle(@round(mousePos.x), @round(mousePos.y), 1 * cameraScale, 1 * cameraScale, rl.Color.red);
    rl.drawTexturePro(
        cursorTexture.*,
        rl.Rectangle.init(0, 0, 16, 16),
        rl.Rectangle.init(cursorPos.x, cursorPos.y, 16 * cameraScale, 16 * cameraScale),
        rl.Vector2.init(0, 0),
        0.0,
        rl.Color.white
    );
}
