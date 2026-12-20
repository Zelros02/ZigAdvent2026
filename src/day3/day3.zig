const std = @import("std");
const Io = std.Io;


fn readFile(io: Io, allocator: std.mem.Allocator, filename: []const u8) ![]u8 {
    const file =  try Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);

    var reader = file.reader(io, &.{});
    const data = try reader.interface.readAllocAll(allocator, try file.length(io));
    
    return data;
}    

const Point = struct {
    node: u8,
    y: usize,
    x: usize,

};

const Arrow = struct {
    y:isize,
    x:isize,

    pub fn between(a: Point, b: Point) Arrow {
        return Arrow {
            .y = @as(isize, @intCast(b.y)) - @as(isize, @intCast(a.y)),
            .x = @as(isize, @intCast(b.x)) - @as(isize, @intCast(a.x))
        };
    }

    pub fn rotate(self: Arrow) Arrow { // Rotates clockwise with the y being reversed in my case
        return Arrow {
            .y = self.x,
            .x = -self.y
        };
    }
};

pub fn addArrow(p: Point, arr: Arrow, forest: []const[]const u8) ?Point { //the check for the bound assumes a square grid. if not the case switch with width and height
    const ny = @as(isize, @intCast(p.y)) + arr.y;
    const nx = @as(isize, @intCast(p.x)) + arr.x;
    const bound = @as(isize, @intCast(forest.len));

    if (ny < bound and ny >= 0 and nx < bound and nx >= 0) return Point{
        .y = @intCast(ny),
        .x = @intCast(nx),
        .node = forest[@intCast(ny)][@intCast(nx)]
    } else return null;
}

fn task1(forest: []const[]const u8, allocator: std.mem.Allocator) !u32 {

    var list: std.ArrayList(Point) = .empty;
    var count: u32 = 0;

    for(forest, 0..) |row, i| {
        for(row, 0..) |node, j| {
            if (node == '#') {
                try list.append(allocator, Point{.node = node, .x = j, .y = i});
            }
        }

        for (list.items, 0..) |a, z| {
            for (list.items[z+1..]) |b| {
                const l = b.x - a.x;
                if (i + l >= forest.len) break;
                if(forest[i+l][a.x] == '#' and forest[i+l][b.x] == '#') count += 1;
            }

        }

        list.clearRetainingCapacity();
    }

    return count;
}

fn task2(forest: []const[]const u8, allocator: std.mem.Allocator) !u32 {
    var list: std.ArrayList(Point) = .empty;
    var count: u32 = 0;

    for (forest, 0..) |row, i| {
        for (row, 0..) |node , j| {
            if(node == '#') try list.append(allocator, Point {.node = node, .x = j, .y = i});
        }
    }

    for (list.items, 0..) |a, z| {
        for (list.items[z+1..]) |b| {
            const arr = Arrow.between(a, b,).rotate();
            const c = addArrow(a, arr, forest) orelse continue;
            const d = addArrow(b, arr, forest) orelse continue;
            if (c.node == '#' and d.node == '#') count += 1;
        }
    }

    return count/2;
}

fn tokenizeForest(data: []const u8, allocator: std.mem.Allocator) ![]const[]const u8 {
    var forest: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.tokenizeAny(u8, data, "\r\n");

    while (lines.next()) |row| {
        try forest.append(allocator, row);
    }

    return try forest.toOwnedSlice(allocator);
}

test "one square" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const grid =
        \\....
        \\.##.
        \\.##.
        \\....
    ;
    const forest = try tokenizeForest(grid, allocator);

    try std.testing.expectEqual(@as(u32, 1), try task1(forest, allocator));
    try std.testing.expectEqual(@as(u32, 1), try task2(forest, allocator));
}

test "one diamond" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const grid =
        \\.....
        \\..#..
        \\.#.#.
        \\..#..
        \\.....
    ;
    const forest = try tokenizeForest(grid, allocator);

    try std.testing.expectEqual(@as(u32, 0), try task1(forest, allocator));
    try std.testing.expectEqual(@as(u32, 1), try task2(forest, allocator));
}

pub fn main(init: std.process.Init) !void {

    const io = init.io;
    const allocator = init.arena.allocator();

    const data = try readFile(io, allocator, "input.txt");
    const forest = try tokenizeForest(data, allocator);

    const count1 = try task1(forest, allocator);
    const count2 = try task2(forest, allocator);

    std.debug.print("Total squares found {d}\n", .{count1});
    std.debug.print("Total squares found with rotations {d}\n", .{count2});
}