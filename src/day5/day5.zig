const std = @import("std");
const Io = std.Io;

pub fn readData(io: Io, allocator: std.mem.Allocator, filename: []const u8) ![]const u8 {
    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);
    var reader = file.reader(io, &.{});

    const data = try reader.interface.readAllocAll(allocator, try file.length(io));
    return data;
}

fn tokenizeData(data: []const u8, allocator: std.mem.Allocator) ![][]const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    var token = std.mem.tokenizeAny(u8, data, "\r\n[] ");

    while (token.next()) |instruction| {
        try list.append(allocator, instruction);
    }

    return try list.toOwnedSlice(allocator);
}

fn rank(instruction: []const u8) u8 {
    return instruction.len;
}

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return rank(a) < rank(b);
}

const Microwave = struct {
    screen: usize = 0,

    fn apply(self: *Microwave, instruction: []const u8) !void {
        switch (instruction.len) {
            1 => self.add(instruction[0] - '0'),
            2 => switch (instruction[0]) {
                '*' => self.mult(instruction[1] - '0'),
                '/' => self.div(instruction[1] - '0'),
                else => return error.UnknownInstruction
            },
            3 => try self.oct(),
            4 => switch (instruction[2]) {
                '>' => try self.replace(instruction[0], instruction[3]),
                else => if (std.mem.eql(u8, instruction, "bksp")) self.bksp() else return error.UnknownInstruction
            },
            else => return error.UnknownInstruction
        }
    }

    fn delete (self: *Microwave) void {
        self.screen = 0;
    }

    fn add(self: *Microwave, number: usize) void {
        self.screen = self.screen * 10 + number;
    }

    fn div(self: *Microwave, number: usize) void {
        self.screen /= number;
    }

    fn mult(self: *Microwave, number: usize) void {
        self.screen *= number;
    }

    fn replace(self: *Microwave, a: u8, b:u8) !void {
        var buf: [20]u8 = undefined;
        const s = try std.fmt.bufPrint(&buf, "{d}", .{self.screen});
        std.mem.replaceScalar(u8, s, a, b);
        self.screen = try std.fmt.parseInt(usize, s, 10);
    }

    fn oct(self: *Microwave) !void {
        var buf: [22]u8 = undefined;
        const s = try std.fmt.bufPrint(&buf, "{o}", .{self.screen});
        self.screen = try std.fmt.parseInt(usize, s, 10);
    }

    fn bksp(self: *Microwave) void {
        self.screen /= 10;
    }
};

fn task1(instructions: [][]const u8) usize {
    std.mem.sort([]const u8, instructions, {}, lessThan);

}




pub fn main(init: std.process.Init) !void {

    const io = init.io;
    const allocator = init.arena.allocator();

    const data = try readData(io, allocator, "input.txt");
    const instructions = try tokenizeData(data, allocator);

    std.debug.print("Instructions:", .{});
    for (instructions) |instruction| {
        std.debug.print(" {s}", .{instruction});
    }
    std.debug.print("\n", .{});

}