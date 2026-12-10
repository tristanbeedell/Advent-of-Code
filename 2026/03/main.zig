const std = @import("std");

const errs = error {NoWidth};

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buf);
    const stdin: *std.Io.Reader = &stdin_reader.interface;

    const alloc = init.gpa;

    var input: std.ArrayList(u8) = .empty;
    defer input.deinit(alloc);

    // need to figure out a better way of doing that!
    try stdin.appendRemaining(alloc, &input, std.Io.Limit.limited(1000000));

    std.debug.print("{s}\n", .{input.items});
    const width = width: {
        var width: usize = 0;
        for (input.items, 0..) |char, index| {
            if (char == '\n') {width = index; break;}
        }
        if (width == 0) {
            return errs.NoWidth;
        }
        break :width width + 1;
    };

    const height = input.items.len / width;

    std.debug.print("width: {d}, height: {d}\n", .{width, height});

    {
        var count: usize = 0;
        for (input.items) |char| {if (char == '#') {
            count += 1;
        }}

        std.debug.print("point count: {d}, squared: {d}\n", .{count, count * count});
    }

    // part 1
    {
        var count: usize = 0;

        // this is defo something like O(n^2), couldn't think of anything better
        // I suppose could just do a linear scan, saving a list of points of interest to check
        // but this does the trick.
        for (0..height) |row| {
            for (input.items[row*width..(row+1)*width], 0..) |char_a, left_col| {
                if (char_a == '#') {
                    for (input.items[row*width + left_col+1..(row+1)*width], 1..) |char_b, side_len| {
                        // prevent out-of-bounds read;
                        // if this would make a square outside of the input, stop.
                        if (row * width + (left_col + side_len) + side_len * width >= input.items.len) break;

                        if (char_b == '#') {
                            const right_col = side_len+left_col;
                            if (input.items[row*width + left_col + side_len * width] == '#'
                                and input.items[row*width + right_col + side_len * width] == '#') {
                                count += 1;
                            }
                        }
                    }
                }
            }
        }

        std.debug.print("part 1: {d}\n", .{count});
    }

    // part 2
    {
        var count: usize = 0;

        // same as above, but instead of scanning for each pair in a row, scan every pair in the whole map.
        for (input.items, 0..) |char_a, idx| {
            if (char_a == '#') {
                for (input.items[idx+1..], idx+1..) |char_b, idx_b| {
                    if (char_b == '#') {

                        const a_y: i32 = @intCast(idx / width);
                        const a_x: i32 = @intCast(idx % width);

                        const b_y: i32 = @intCast(idx_b / width);
                        const b_x: i32 = @intCast(idx_b % width);

                        if (b_x <= a_x) continue;

                        const yd: i32 = b_y - a_y;
                        const xd: i32 = b_x - a_x;

                        const c_y = a_y + xd;
                        const c_x = a_x - yd;

                        const d_y = b_y + xd;
                        const d_x = b_x - yd;

                        if (c_y < 0 or c_x < 0 or d_y < 0 or d_x < 0 or
                            c_y >= height or d_y >= height or c_x >= width or d_x > width
                        ) {
                            // std.debug.print("nope: ", .{});
                            // if (c_y < 0) std.debug.print("{d} < 0 :: ", .{ c_y });
                            // if (c_x < 0) std.debug.print("{d} < 0 :: ", .{ c_x });
                            // if (d_y < 0) std.debug.print("{d} < 0 :: ", .{ d_y });
                            // if (d_x < 0) std.debug.print("{d} < 0 :: ", .{ d_x });
                            // std.debug.print("\n", .{});
                            continue;
                        }

                        const char_c = input.items[@as(usize, @intCast(c_y)) * width + @as(usize, @intCast(c_x))];
                        const char_d = input.items[@as(usize, @intCast(d_y)) * width + @as(usize, @intCast(d_x))];

                        if (char_c != '#' or char_d != '#') {
                            continue;
                        }

                        count += 1;

                        // std.debug.print("({d},{d})({d},{d}) : ({d},{d})({d},{d})\n", .{
                        //     a_y, a_x,
                        //     b_y, b_x,
                        //     c_y, c_x,
                        //     d_y, d_x,
                        // });
                    }
                }
            }
        }

        std.debug.print("part 2: {d}\n", .{count});
    }
}
