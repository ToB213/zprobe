const std = @import("std");

pub const Endpoint = struct {
    host: []const u8,
    port: u16,
};

pub const ParseError = error{
    MissigSeparator,
    InvalidPort,
    EmptyHost,
    MissingPort,
};
