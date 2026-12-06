const std = @import("std");

const InputErr = error{InvalidColour};

fn charToNum(char: u8) InputErr!u16 {
    return switch (char) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => InputErr.InvalidColour,
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buf: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buf);
    const stdin: *std.Io.Reader = &stdin_reader.interface;

    const instructions = try stdin.takeDelimiter('\n') orelse unreachable;

    var counts: [6]u16 = @splat(0);

    var dist: u16 = 0;
    var laps: u16 = 0;
    for (instructions) |col| {
        const n = try charToNum(col);
        counts[n] += 1;
        if (n <= dist % 6) {
            laps += 1;
        }
        dist = n;
    }

    std.debug.print("{d} laps + {d} = {d}\n", .{ laps, dist, laps * 6 + dist });

    // ideal order is all 0s, then all 5s (or mod -1) then -2s, -3s, -4s, -5s
    // this solution assumes non-zero o, so we end with dist = 1
    const max_dist = (counts[0] + counts[5] + counts[4] + counts[3] + counts[2] + counts[1] - 1) * 6 + 1;
    std.debug.print("{any} = {d}\n", .{ counts, max_dist });
}
