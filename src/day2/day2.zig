const std = @import("std");
const Io = std.Io;

fn readFile (filename: []const u8, allocator: std.mem.Allocator, io: Io) ![]u8 {
    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);
    var reader = file.reader(io, &.{});

    const data = try reader.interface.readAllocAll(allocator, try file.length(io));

    return data;
}

const Color = enum {r, o, y, g, b, v};

const Graph = struct {
    data: std.EnumArray(Color, std.EnumArray(Color, ?u8)),

    fn init() Graph {
        @setEvalBranchQuota(10_000);
        var g: Graph = .{
            .data = .initFill(.initFill (null))
        };

        const n = std.enums.values(Color).len;
        for (std.enums.values(Color)) |from| {
            for (std.enums.values(Color)) |to| {
                const cost: usize = n - (n - @backingInt(to) + @backingInt(from)) % n; 
                g.data.getPtr(from).set(to, @intCast(cost));
            }
        }

        return g;
    }

    fn getCost (self: *const Graph, A: ?Color, B: ?Color) ?u8 {
        if (A == null or B == null) return null;
        return self.data.get(A.?).get(B.?);
    }

    fn walk (self: *const Graph, path: []const u8) !u32 {
        var tCost: u32 = 0;
        var curr: ?Color = Color.r;
        var next: ?Color = null;
        for (path) |value| {
            next = std.meta.stringToEnum(Color, (&value)[0..1]) orelse return error.WrongColor;
            tCost += self.getCost(curr, next) orelse return error.InvalidEdge;
            curr = next;
        }

        return tCost;
    }
};

fn task1(g: Graph, path: []const u8) !void {
    const cost = try g.walk(std.mem.trimEnd(u8, path, "\r\n"));
    std.debug.print("Walked a total of {d}\n", .{cost});
}

fn task2(path: []const u8) !void {
    const n = std.enums.values(Color).len;

    var count: [n]u32= @splat(0);

    for (path) |node| {
        const color = std.meta.stringToEnum(Color, (&node)[0..1]) orelse return error.WrongColor;
        count[@backingInt(color)] += 1;
    }

    var k = n;
    var longestSize: usize = 0;
    var lastColorIdx: usize = 0; 
    while (k > 0) : (k -=1) {
        if (count[k%n] == 0) {continue;}
        longestSize += count[k%n] * n ;
        longestSize -= ((n - k + lastColorIdx) % n);
        // std.debug.print("Adding {d} for color {d} subtracting {d}\n", .{count[k%n] * n, k%n, ((n - k + lastColorIdx) % n)});
        lastColorIdx = k % 6;
    }
    // roygbv
    // rrrvvvo  -> nr r * 6 + n3 v * 6 + nr o * 6 - 5 
    std.debug.print("Best path {d}\n", .{longestSize});
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const aloc = init.arena.allocator();

    const g = comptime Graph.init();

    const data = try readFile("input.txt", aloc, io);
    const path = std.mem.trimEnd(u8, data, "\r\n");
    try task1(g, path);
    try task2(path);

}