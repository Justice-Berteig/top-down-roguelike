const std = @import("std");

const rl = @import("raylib");

const pathForTexture = @import("resources.zig").pathForTexture;
const Texture = @import("resources.zig").Texture;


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


    var player: Player = Player{ .x = 50, .y = 50 };
    const playerTexture: rl.Texture2D = rl.loadTexture(pathForTexture(Texture.lil_guy)) catch unreachable;
    defer rl.unloadTexture(playerTexture);

    const cursorTexture: rl.Texture2D = rl.loadTexture(pathForTexture(Texture.cursor)) catch unreachable;
    defer rl.unloadTexture(cursorTexture);


    while (!rl.windowShouldClose()) {
        tick(&player);
        draw(&player, &playerTexture, &cursorTexture);
    }
}


fn tick(player: *Player) void {
    if(rl.isKeyDown(rl.KeyboardKey.w)) player.y -= 5;
    if(rl.isKeyDown(rl.KeyboardKey.s)) player.y += 5;
    if(rl.isKeyDown(rl.KeyboardKey.a)) player.x -= 5;
    if(rl.isKeyDown(rl.KeyboardKey.d)) player.x += 5;
}


fn draw(player: *Player, playerTexture: *const rl.Texture2D, cursorTexture: *const rl.Texture2D) void {
    rl.beginDrawing();
    defer rl.endDrawing();

    rl.clearBackground(.white);

    rl.drawTexturePro(
        playerTexture.*,
        rl.Rectangle.init(0, 0, 16, 16),
        rl.Rectangle.init(player.x, player.y, 16 * cameraScale, 16 * cameraScale),
        rl.Vector2.init(0, 0),
        0.0,
        rl.Color.white
    );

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
