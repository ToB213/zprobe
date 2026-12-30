const std = @import("std");
const endpoint = @import("endpoint.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var args = try init.minimal.args.iterateAllocator(init.gpa);
    defer args.deinit();

    _ = args.next(); // skip program name

    const command = args.next() orelse {
        std.debug.print("Usage: zprobe tcp <host:port>\n", .{});
        return;
    };

    if (!std.mem.eql(u8, command, "tcp")) {
        std.debug.print("Unknown command: {s}\n", .{command});
        return;
    }

    const ep_text = args.next() orelse {
        std.debug.print("Usage: zprobe tcp <host:port>\n", .{});
        return;
    };

    if (args.next()) |extra| {
        std.debug.print("Unexpected argument: {s}\n", .{extra});
        return;
    }

    const ep = endpoint.parse(ep_text) catch |err| {
        switch (err) {
            error.MissingSeparator => {
                std.debug.print("Missing ':' separator in '{s}'\n", .{ep_text});
            },
            error.InvalidPort => {
                std.debug.print("Invalid port in '{s}'\n", .{ep_text});
            },
            error.EmptyHost => {
                std.debug.print("Empty host in '{s}'\n", .{ep_text});
            },
            error.MissingPort => {
                std.debug.print("Missing port in '{s}'\n", .{ep_text});
            },
        }
        return;
    };

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writerStreaming(
        io,
        &stdout_buffer,
    );

    const writer = &stdout_writer.interface;

    try writer.print("Host: {s}\n", .{ep.host});
    try writer.print("Port: {}\n", .{ep.port});

    try stdout_writer.flush();
}
