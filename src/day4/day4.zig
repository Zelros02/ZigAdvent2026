const std = @import("std");
const Io = std.Io;

pub fn readData(io: Io, allocator: std.mem.Allocator, filename: []const u8) ![]const u8 {
    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);
    var reader = file.reader(io, &.{});

    const data = try reader.interface.readAllocAll(allocator, try file.length(io));
    return data;
}

fn tokenizeData(data: []const u8, allocator: std.mem.Allocator) ![]const []const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    var token = std.mem.tokenizeAny(u8, data, "\r\n");

    while (token.next()) |barcode| {
        try list.append(allocator, barcode);
    }

    return try list.toOwnedSlice(allocator);
}


const Color = enum(u8) { 
    r = 0b0000_0001,
    o = 0b0000_0010,
    y = 0b0000_0100,
    g = 0b0000_1000,
    b = 0b0001_0000,
    v = 0b0010_0000,
    wildcard = 0b1111_1111
};

fn bitAt(barcode: []const u8, idx: usize) !u8 {
    const s = barcode[idx .. idx + 1];
    const c = std.meta.stringToEnum(Color, s) orelse
        if (s[0] == '?') Color.wildcard else return error.UnknownColor;
    return @backingInt(c);
}
fn task1(barcodes: []const[]const u8) !usize {
    var total: usize = 0;
    for (barcodes) |barcode| {
        minlookup: for (1..barcode.len + 1) |set_size| {
            for (0..set_size) |z| {
                var allowed: u8 = @backingInt(Color.wildcard);
                var i: usize = 0;
                while (i * set_size + z < barcode.len) : (i += 1) {
                    allowed &= try bitAt(barcode, i * set_size + z);
                    if (allowed == 0) continue :minlookup;
                }
            }
            total += set_size;
            break;
        }
    }
    return total;
}


fn task2(barcodes: []const[]const u8, allocator: std.mem.Allocator) !usize {
    const giantBarcode = try std.mem.concat( allocator, u8, barcodes);
    const one = [_][]const u8{giantBarcode};
    return try task1(&one);
}

fn expectMin(line: []const u8, expected: usize) !void {
    const one = [_][]const u8{line};
    try std.testing.expectEqual(expected, try task1(&one));
}

test "task1 examples" {
    try expectMin("rgbrgbrgbr", 3);
    try expectMin("?rv", 2);
    try expectMin("o??v???y", 5);
    try expectMin("??bg?v??", 4);
    try expectMin("??b?????", 1);
    try expectMin("???", 1);

    const all = [_][]const u8{
        "rgbrgbrgbr",
        "?rv",
        "o??v???y",
        "??bg?v??",
        "??b?????",
        "???",
    };
    try std.testing.expectEqual(@as(usize, 16), try task1(&all));
}

test "task2 example" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const barcodes = [_][]const u8{
        "rro??",
        "?g",
        "?g???",
        "??r?????",
        "??g?",
        "??",
        "yy?v?o",
        "???v",
        "b?g??",
        "?y??v?or",
        "????r?o",
        "??",
        "?????",
        "?r??v?r",
    };

    try std.testing.expectEqual(@as(usize, 16), try task2(&barcodes, allocator));
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    const data = try readData(io, allocator, "input.txt");
    const barcodes = try tokenizeData(data, allocator);

    const total = try task1(barcodes);
    std.debug.print("Total barcodes {d}\n", .{total});
    const giantTotal = try task2(barcodes, allocator);
    std.debug.print("Total for giant barcode {d}\n", .{giantTotal});
}
