const std = @import("std");

fn solve(barcode: []u8) usize {
    if (barcode.len <= 1) return 0;
    len_check: for (1..barcode.len) |len| {
        for (0..len) |pos| {
            var col: u8 = 0;
            var i = pos;
            pos_check: while (i < barcode.len) : (i += len) {
                const char = barcode[i];
                if (char == '?') continue :pos_check;
                if (col == 0) {
                    col = char;
                    continue :pos_check;
                }
                if (char != col) {
                    continue :len_check;
                }
            }
        }
        return len;
    }
    return barcode.len;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buf: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buf);
    const stdin: *std.Io.Reader = &stdin_reader.interface;

    const alloc = init.gpa;
    var input: std.ArrayList(u8) = .empty;
    defer input.deinit(alloc);

    // part 1
    {
        var total: usize = 0;

        while (try stdin.takeDelimiter('\n')) |barcode| {
            // so i can reuse in part 2
            try input.appendSlice(alloc, barcode);
            total += solve(barcode);
        }

        std.debug.print("part 1: {d}\n", .{total});
    }

    // part 2
    {
        std.debug.print("part 2: {d}\n", .{solve(input.items)});
    }
}
