const rl = @import("raylib");


pub fn vecAdd(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x + v2.x, v1.y + v2.y);
}

pub fn vecSub(v1: rl.Vector2, v2: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(v1.x - v2.x, v1.y - v2.y);
}
