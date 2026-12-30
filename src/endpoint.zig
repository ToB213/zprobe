const std = @import("std");

pub const Endpoint = struct {
    host: []const u8,
    port: u16,
};

pub const ParseError = error{
    MissingSeparator,
    InvalidPort,
    EmptyHost,
    MissingPort,
};

pub fn parse(text: []const u8) ParseError!Endpoint {
    const index = std.mem.lastIndexOfScalar(u8, text, ':') orelse return ParseError.MissingSeparator;
    const host = text[0..index];
    const port_text = text[index + 1 ..];

    if (port_text.len == 0) return ParseError.MissingPort;
    if (host.len == 0) return ParseError.EmptyHost;

    const port = std.fmt.parseInt(u16, port_text, 10) catch return ParseError.InvalidPort;

    if (port < 1 or port > 65535) {
        return ParseError.InvalidPort;
    }

    return Endpoint{
        .host = host,
        .port = port,
    };
}
