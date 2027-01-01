const std = @import("std");

const rl = @import("raylib");

const util = @import("util.zig");


pub const UnalignedRect = struct{
    p1: rl.Vector2,
    p2: rl.Vector2,
    p3: rl.Vector2,
    p4: rl.Vector2,
};


pub fn moveUnalignedRectangle(
    rect    : *UnalignedRect,
    movement: rl.Vector2
) void {
    rect.p1 = util.vecAdd(rect.p1, movement);
    rect.p2 = util.vecAdd(rect.p2, movement);
    rect.p3 = util.vecAdd(rect.p3, movement);
    rect.p4 = util.vecAdd(rect.p4, movement);
}


pub fn rotateUnalignedRectangle(
    rect    : *UnalignedRect,
    rotation: f32
) void {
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
    // Draw edges
    rl.drawLineV(rect.p1, rect.p2, colour);
    rl.drawLineV(rect.p2, rect.p3, colour);
    rl.drawLineV(rect.p3, rect.p4, colour);
    rl.drawLineV(rect.p4, rect.p1, colour);

    // Draw cross through center
    const center: rl.Vector2 = rl.Vector2.init(
        (rect.p1.x + rect.p3.x) / 2,
        (rect.p1.y + rect.p3.y) / 2,
    );
    rl.drawLineV(center, rect.p1, colour);
    rl.drawLineV(center, rect.p2, colour);
    rl.drawLineV(center, rect.p3, colour);
    rl.drawLineV(center, rect.p4, colour);
}


pub fn isIntersecting(
    unalignedRect: *const UnalignedRect,
    alignedRect  : *const rl.Rectangle
) bool {
    const unalignedPoints: [4]rl.Vector2 = [4]rl.Vector2{
        unalignedRect.p1,
        unalignedRect.p2,
        unalignedRect.p3,
        unalignedRect.p4,
    };

    // Since one rectangle is axis aligned, check x and y axes first
    // Checking x axis:
    var unalignedMin: f32 = std.math.floatMax(f32);
    var unalignedMax: f32 = -std.math.floatMax(f32);
    for(unalignedPoints) |point| {
        if(point.x < unalignedMin) {
            unalignedMin = point.x;
        }
        if(point.x > unalignedMax) {
            unalignedMax = point.x;
        }
    }
    var alignedMin  : f32 = alignedRect.x;
    var alignedMax  : f32 = alignedRect.x + alignedRect.width;

    if(unalignedMin > alignedMax or alignedMin > unalignedMax) {
        return false;
    }

    // Checking y axis:
    unalignedMin = std.math.floatMax(f32);
    unalignedMax = -std.math.floatMax(f32);
    for(unalignedPoints) |point| {
        if(point.y < unalignedMin) {
            unalignedMin = point.y;
        }
        if(point.y > unalignedMax) {
            unalignedMax = point.y;
        }
    }
    alignedMin = alignedRect.y;
    alignedMax = alignedRect.y + alignedRect.height;

    if(unalignedMin > alignedMax or alignedMin > unalignedMax) {
        return false;
    }

    // Check unaligned axes now
    const alignedPoints: [4]rl.Vector2 = [4]rl.Vector2{
        rl.Vector2.init(alignedRect.x                    , alignedRect.y),
        rl.Vector2.init(alignedRect.x + alignedRect.width, alignedRect.y),
        rl.Vector2.init(alignedRect.x + alignedRect.width, alignedRect.y + alignedRect.height),
        rl.Vector2.init(alignedRect.x                    , alignedRect.y + alignedRect.height),
    };

    // Checking first unaligned axis:
    unalignedMin = std.math.floatMax(f32);
    unalignedMax = -std.math.floatMax(f32);
    alignedMin   = std.math.floatMax(f32);
    alignedMax   = -std.math.floatMax(f32);

    var unalignedAxis: rl.Vector2 = util.vecSub(unalignedRect.p1, unalignedRect.p2);
    var projectedLength: f32 = 0;

    for(unalignedPoints) |point| {
        projectedLength = util.vecLength(point) * std.math.cos(util.vecAngleBetween(point, unalignedAxis));
        if(projectedLength < unalignedMin) {
            unalignedMin = projectedLength;
        }
        if(projectedLength > unalignedMax) {
            unalignedMax = projectedLength;
        }
    }
    for(alignedPoints) |point| {
        projectedLength = util.vecLength(point) * std.math.cos(util.vecAngleBetween(point, unalignedAxis));
        if(projectedLength < alignedMin) {
            alignedMin = projectedLength;
        }
        if(projectedLength > alignedMax) {
            alignedMax = projectedLength;
        }
    }

    if(unalignedMin > alignedMax or alignedMin > unalignedMax) {
        return false;
    }

    // Checking second unaligned axis:
    unalignedMin = std.math.floatMax(f32);
    unalignedMax = -std.math.floatMax(f32);
    alignedMin   = std.math.floatMax(f32);
    alignedMax   = -std.math.floatMax(f32);

    unalignedAxis = util.vecSub(unalignedRect.p1, unalignedRect.p4);

    for(unalignedPoints) |point| {
        projectedLength = util.vecLength(point) * std.math.cos(util.vecAngleBetween(point, unalignedAxis));
        if(projectedLength < unalignedMin) {
            unalignedMin = projectedLength;
        }
        if(projectedLength > unalignedMax) {
            unalignedMax = projectedLength;
        }
    }
    for(alignedPoints) |point| {
        projectedLength = util.vecLength(point) * std.math.cos(util.vecAngleBetween(point, unalignedAxis));
        if(projectedLength < alignedMin) {
            alignedMin = projectedLength;
        }
        if(projectedLength > alignedMax) {
            alignedMax = projectedLength;
        }
    }

    if(unalignedMin > alignedMax or alignedMin > unalignedMax) {
        return false;
    }

    return true;
}
