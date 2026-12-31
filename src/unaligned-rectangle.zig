const std = @import("std");

const rl = @import("raylib");

const util = @import("util.zig");


pub const UnalignedRect = struct{
    p1: rl.Vector2,
    p2: rl.Vector2,
    p3: rl.Vector2,
    p4: rl.Vector2,
};


pub fn moveUnalignedRectangle(rect: *UnalignedRect, movement: rl.Vector2) void {
    rect.p1 = util.vecAdd(rect.p1, movement);
    rect.p2 = util.vecAdd(rect.p2, movement);
    rect.p3 = util.vecAdd(rect.p3, movement);
    rect.p4 = util.vecAdd(rect.p4, movement);
}


pub fn rotateUnalignedRectangle(rect: *UnalignedRect, rotation: f32) void {
    // Find center of rectangle.
    const center: rl.Vector2 = rl.Vector2.init(
        (rect.p1.x + rect.p3.x) / 2,
        (rect.p1.y + rect.p3.y) / 2,
    );

    // Rotate each point around center.
    var points: [4]rl.Vector2 = [4]rl.Vector2{
        util.vecSub(rect.p1, center),
        util.vecSub(rect.p2, center),
        util.vecSub(rect.p3, center),
        util.vecSub(rect.p4, center),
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

    rect.p1 = util.vecAdd(points[0], center);
    rect.p2 = util.vecAdd(points[1], center);
    rect.p3 = util.vecAdd(points[2], center);
    rect.p4 = util.vecAdd(points[3], center);
}


pub fn drawUnalignedRectangle(
    rect  : *UnalignedRect,
    colour: rl.Color
) void {
    rl.drawLineV(rect.p1, rect.p2, colour);
    rl.drawLineV(rect.p2, rect.p3, colour);
    rl.drawLineV(rect.p3, rect.p4, colour);
    rl.drawLineV(rect.p4, rect.p1, colour);
    const center: rl.Vector2 = rl.Vector2.init(
        (rect.p1.x + rect.p3.x) / 2,
        (rect.p1.y + rect.p3.y) / 2,
    );
    rl.drawLineV(center, rect.p1, colour);
    rl.drawLineV(center, rect.p2, colour);
    rl.drawLineV(center, rect.p3, colour);
    rl.drawLineV(center, rect.p4, colour);
}
