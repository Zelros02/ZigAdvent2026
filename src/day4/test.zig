// day: barcode printer
// Build/run (Zig 0.17 / master):
//   put your puzzle input next to this file as `input.txt`, then
//   zig run barcodes.zig
//   zig test barcodes.zig      (runs the example from the puzzle)

const std = @import("std");

const input = @embedFile("input.txt");

/// True if repeating the first `p` instructions can reproduce `s`.
/// Each group of positions i, i+p, i+2p, ... must not contain two
/// different known colors ('?' matches anything).
///
/// From each known position we only look ahead to the next known
/// position in the same group. Each group gets walked once that way,
/// so one check costs O(n).
fn validPeriod(s: []const u8, p: usize) bool {
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (c == '?') continue;
        var j = i + p;
        while (j < s.len) : (j += p) {
            const d = s[j];
            if (d != '?') {
                if (d != c) return false;
                break; // the next known color takes over from here
            }
        }
    }
    return true;
}

/// Fewest instructions needed to print barcode `s`.
fn minInstructions(s: []const u8) usize {
    if (s.len == 0) return 0;
    for (1..s.len + 1) |p| {
        if (validPeriod(s, p)) return p;
    }
    return s.len; // not reached: p == s.len always works
}

fn solve(text: []const u8) u64 {
    var total: u64 = 0;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t");
        if (line.len == 0) continue;
        total += minInstructions(line);
    }
    return total;
}

pub fn main() void {
    std.debug.print("{d}\n", .{solve(input)});
}

test "individual barcodes" {
    try std.testing.expectEqual(@as(usize, 3), minInstructions("rgbrgbrgbr"));
    try std.testing.expectEqual(@as(usize, 2), minInstructions("?rv"));
    try std.testing.expectEqual(@as(usize, 5), minInstructions("o??v???y"));
    try std.testing.expectEqual(@as(usize, 4), minInstructions("??bg?v??"));
    try std.testing.expectEqual(@as(usize, 1), minInstructions("??b?????"));
    try std.testing.expectEqual(@as(usize, 1), minInstructions("???"));
}

test "example total" {
    const example =
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ;
    try std.testing.expectEqual(@as(u64, 16), solve(example));
}