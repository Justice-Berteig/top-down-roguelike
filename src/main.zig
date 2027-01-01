const std = @import("std");

const rl = @import("raylib");

const pathForTexture = @import("resources.zig").pathForTexture;
const Texture = @import("resources.zig").Texture;
const ur = @import("unaligned-rectangle.zig");


const cameraScale: f32 = 5;

const Player = struct{
    x: f32,
    y: f32,
};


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

    var unalignedRectangle: ur.UnalignedRect = ur.UnalignedRect{
        .p1 = rl.Vector2.init(120, 200),
        .p2 = rl.Vector2.init(300, 200),
        .p3 = rl.Vector2.init(300, 300),
        .p4 = rl.Vector2.init(120, 300),
    };


    while (!rl.windowShouldClose()) {
        tick(&player, &unalignedRectangle);
        draw(&player, &playerTexture, &cursorTexture, &unalignedRectangle);
    }
}


fn tick(player: *Player, unalignedRectangle: *ur.UnalignedRect) void {
    _ = player;
    // if(rl.isKeyDown(rl.KeyboardKey.w)) player.y -= 2;
    // if(rl.isKeyDown(rl.KeyboardKey.s)) player.y += 2;
    // if(rl.isKeyDown(rl.KeyboardKey.a)) player.x -= 2;
    // if(rl.isKeyDown(rl.KeyboardKey.d)) player.x += 2;

    if(rl.isKeyDown(rl.KeyboardKey.w)) ur.moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(0, -1));
    if(rl.isKeyDown(rl.KeyboardKey.s)) ur.moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(0, 1));
    if(rl.isKeyDown(rl.KeyboardKey.a)) ur.moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(-1, 0));
    if(rl.isKeyDown(rl.KeyboardKey.d)) ur.moveUnalignedRectangle(unalignedRectangle, rl.Vector2.init(1, 0));
 
    if(rl.isKeyDown(rl.KeyboardKey.q)) ur.rotateUnalignedRectangle(unalignedRectangle, -0.01);
    if(rl.isKeyDown(rl.KeyboardKey.e)) ur.rotateUnalignedRectangle(unalignedRectangle, 0.01);
}


fn draw(player: *Player, playerTexture: *const rl.Texture2D, cursorTexture: *const rl.Texture2D, unalignedRectangle: *ur.UnalignedRect) void {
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


    const aaRect: rl.Rectangle = rl.Rectangle.init(400, 300, 150, 200);
    const inter: bool = ur.isIntersecting(unalignedRectangle, &aaRect);

    rl.drawRectangleRec(aaRect, rl.Color.green);
    if(inter) {
        ur.drawUnalignedRectangle(unalignedRectangle, rl.Color.red);
    }
    else {
        ur.drawUnalignedRectangle(unalignedRectangle, rl.Color.blue);
    }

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
