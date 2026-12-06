const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buf: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buf);
    const stdin: *std.Io.Reader = &stdin_reader.interface;

    // all the nums are 3 digit, parseInt's a good enough hash func
    var num_map: [1000]u8 = @splat(0);

    while (try stdin.takeDelimiter('\n')) |line| {
        const num = std.fmt.parseInt(u16, line, 10) catch break;
        num_map[num] += 1;
    }

    var most_common: [3]u32 = undefined;
    var least_common: [3]u32 = undefined;

    // there's probably a better alg for this
    for (0..3) |i| {
        var high: u8 = 0;
        var low: u8 = std.math.maxInt(u8);

        for (num_map, 0..) |count, num| {
            if (count > high) {
                most_common[i] = @intCast(num);
                high = count;
            } else if (count > 0 and count < low) {
                least_common[i] = @intCast(num);
                low = count;
            }
        }

        num_map[most_common[i]] = 0;
        num_map[least_common[i]] = 0;
    }

    std.debug.print("most common: {d}\n", .{most_common[0] * most_common[1] * most_common[2]});
    std.debug.print("least common: {d}\n", .{least_common[0] * least_common[1] * least_common[2]});
}
