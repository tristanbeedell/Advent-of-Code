const std = @import("std");

fn append(A: usize, _: u8, in: usize) usize {
    return in * 10 + A;
}
fn mul(A: usize, _: u8, in: usize) usize {
    return in * A;
}
fn div(A: usize, _: u8, in: usize) usize {
    return in / A;
}
fn tr(A: usize, B: u8, in: usize) usize {
    var buf: [12]u8 = undefined;
    const result = std.mem.print(&buf, "{d}", .{in}) catch @panic("tr fail");
    for (result, 0..) |char, i| {
        if (char == '0' + @as(u8, @intCast(A))) {
            result[i] = B;
        }
    }
    return std.fmt.parseInt(usize, result, 10) catch @panic("tr fail");
}
fn oct(_: usize, _: u8, in: usize) usize {
    var buf: [12]u8 = undefined;
    const result = std.mem.print(&buf, "{o}", .{in}) catch @panic("oct fail");
    return std.fmt.parseInt(usize, result, 10) catch @panic("oct fail");
}
fn bksp(_: usize, _: u8, in: usize) usize {
    return in / 10;
}
fn none(_: usize, _: u8, in: usize) usize {
    return in;
}

test "oct" {
    try std.testing.expectEqual(143, oct(0, 0, 99));
}

test "tr" {
    try std.testing.expectEqual(9234567890, tr(1, 9, 1234567890));
}

const Button = struct {
    A: usize,
    B: u8,
    func: *const fn (usize, u8, usize) usize,
    pub fn press(self: *const Button, in: usize) usize {
        return self.func(self.A, self.B, in);
    }
};

const ParseState = enum { new, tr, mul, div, oct, bksp };

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buf: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buf);
    const stdin: *std.Io.Reader = &stdin_reader.interface;

    const input = try stdin.takeDelimiter('\n') orelse unreachable;

    std.debug.print("{s}\n", .{input});

    // ok, so initially, I think this is an O(n!) algorithm, trying every combo of buttons
    // part one only requires 3 buttons, so actually not that bad
    // but actually, I'm mistaken, as you can hit the same button many times.
    // so for part one I'm looking at O(n^3)
    // but for the actual input, n = 9, so nbd.

    var buttons: std.ArrayList(Button) = .empty;
    defer buttons.deinit(init.gpa);

    // initialise with the null button
    try buttons.append(init.gpa, .{
        .A = 0,
        .B = 0,
        .func = &none,
    });

    // parse input
    {
        var A: usize = 0;
        var B: u8 = 0;
        var state: ParseState = .new;
        for (input) |char| {
            switch (char) {
                '0'...'9' => {
                    if (state == .tr) {
                        B = char;
                    } else {
                        A = @intCast(char - '0');
                    }
                },
                '-' => {
                    state = .tr;
                },
                '*' => {
                    state = .mul;
                },
                '/' => {
                    state = .div;
                },
                'o' => {
                    state = .oct;
                },
                'b' => {
                    state = .bksp;
                },
                '[' => {
                    state = .new;
                },
                ']' => {
                    try buttons.append(init.gpa, switch (state) {
                        .new => .{ .A = A, .B = 0, .func = &append },
                        .mul => .{ .A = A, .B = 0, .func = &mul },
                        .div => .{ .A = A, .B = 0, .func = &div },
                        .tr => .{ .A = A, .B = B, .func = &tr },
                        .oct => .{ .A = 0, .B = 0, .func = &oct },
                        .bksp => .{ .A = 0, .B = 0, .func = &bksp },
                    });
                },
                else => {},
            }
        }
    }

    // part 1
    {
        // largest possible number is 999
        var seen: std.bit_set.Static(1000) = .empty;
        for (buttons.items) |a| {
            for (buttons.items) |b| {
                for (buttons.items) |c| {
                    seen.set(c.press(b.press(a.press(0))));
                }
            }
        }

        var total: usize = 0;
        var it = seen.iterator(.{});
        while (it.next()) |val| {
            total += val;
        }

        std.debug.print("part 1: {d}\n", .{total});
    }

    // part 2
    // OK... I knew something like this would happen.
    // since there's no theoritical limit to the number of button presses,
    // the search space is now infinite.
    // i.e, you could press [9] [bksp] forever.
    // however, after [9] [bksp] you get back to the initial value, so we don't
    // need to try the [9] branch again, it will produce the same tree.
    {
        // largest possible number is 9999 now
        var seen: std.bit_set.Static(10000) = .empty;
        try_buttons(&seen, buttons, 0);

        var total: usize = 0;
        var it = seen.iterator(.{});
        while (it.next()) |val| {
            total += val;
        }

        std.debug.print("part 2: {d}\n", .{total});
    }
}

fn try_buttons(seen: *std.bit_set.Static(10000), buttons: std.ArrayList(Button), init: usize) void {
    if (seen.*.isSet(init)) return;
    seen.*.set(init);
    for (buttons.items) |button| {
        const val = button.press(init);
        if (val > 9999) continue;
        try_buttons(seen, buttons, val);
    }
}
