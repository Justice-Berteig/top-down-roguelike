const std = @import("std");

const rl = @import("raylib");


pub fn radToDeg(rad: f32) f32 {
    return (180 / std.math.pi) * rad;
}


pub fn vecLength(vec: rl.Vector2) f32 {
    return std.math.sqrt(
        std.math.pow(f32, vec.x, 2) + std.math.pow(f32, vec.y, 2)
    );
}


pub fn vecAdd(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x + v2.x, v1.y + v2.y);
}


pub fn vecSub(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x - v2.x, v1.y - v2.y);
}


pub fn vecRotate(vec: rl.Vector2, rotation: f32) rl.Vector2 {
    const lengthFromOrigin: f32 = vecLength(vec);

    var angle: f32 = std.math.asin(vec.y / lengthFromOrigin);
    if(vec.x < 0) {
        angle = std.math.pi - angle;
    }

    return rl.Vector2.init(
        std.math.cos(angle + rotation) * lengthFromOrigin,
        std.math.sin(angle + rotation) * lengthFromOrigin,
    );
}


pub fn vecAngleBetween(v1: rl.Vector2, v2: rl.Vector2) f32 {
    return std.math.acos(
          ((v1.x * v2.x) + (v1.y * v2.y))
        / (vecLength(v1) * vecLength(v2))
    );
}
