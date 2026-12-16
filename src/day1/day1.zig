const std = @import("std");
const Io = std.Io;

fn getCount(init: std.process.Init) ![1000]u16 {
    const io = init.io;
    const file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer file.close(io);
    
    var reader = std.Io.File.reader(file, io, &.{});
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const alocator = arena.allocator();

    const data = try reader.interface.readAllocAll(alocator, try file.length(io));
    
    var iter = std.mem.tokenizeAny(u8, data, "\r\n");
    
    var count: [1000]u16 = @splat(0);
    
    while(iter.next()) |token| {
        const number = try std.fmt.parseInt(u16, token, 10);
        // std.debug.print("{d}\n", .{number});
        count[number] += 1;
        // break;
    }

    return count;
}

fn task1(count: []const u16) !void {
    var first: ?usize = null;
    var second: ?usize = null;
    var third: ?usize = null;
    // std.debug.print("{d}\n", .{count[364]});
    for (count, 0..) |occurence, idx| {
        if (first == null or occurence > count[first.?]) {
            third = second;
            second = first;
            first = idx;
            
        } else if (second == null or occurence > count[second.?]) {
            third = second;
            second = idx;
        } else if (third == null or occurence > count[third.?]) {
            third = idx;
        }
    }

    if (first == null or second == null or third == null) {
        std.debug.print("Err, 3 numbers not found\n", .{});
        return;
    }

    const product: usize = first.? * second.? * third.?;
    std.debug.print("Top 3 numbers are {d} {d} {d} with a product of {d}\n",
     .{first.?, second.?, third.?, product});
}

fn task2(count: []const u16) !void {

    var last: ?usize = null;
    var slast: ?usize = null;
    var tlast: ?usize = null;
    for (count, 0..) |occurence, idx| {
        if (occurence > 0) {
            if (last == null or occurence < count[last.?]) {
                tlast = slast;
                slast = last;
                last = idx;
                
            } else if (slast == null or occurence < count[slast.?]) {
                tlast = slast;
                slast = idx;
            } else if (tlast == null or occurence < count[tlast.?]) {
                tlast = idx;
            }
        }
    }

    if (last == null or slast == null or tlast == null) {
        std.debug.print("Err, 3 numbers not found\n", .{});
        return;
    }

    const product: usize = last.? * slast.? * tlast.?;
    std.debug.print("Last 3 numbers are {d} {d} {d} with a product of {d}\n",
     .{last.?, slast.?, tlast.?, product});
}


pub fn main(init: std.process.Init) !void {

    const count = try getCount(init);
    try task1(&count);
    try task2(&count);
}