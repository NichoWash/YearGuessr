const std = @import("std");
const Io = std.Io;
const Client = std.http.Client;
const Server = std.http.Server;
const Random = std.Random;
const Feed = @import("feed.zig").Feed;
const Seed = @import("feed.zig").Seed;
const InputDate = @import("feed.zig").InputDate;
const Event = @import("feed.zig").Event;
const GameProperties = @import("game.zig").GameProperties;
const Game = @import("game.zig").Game;


pub fn main(init: std.process.Init) !void {

    const gameProperties = GameProperties{
        .quantity = 5,
    };
    var game = Game.init(init.gpa, init.io,  gameProperties);
    const inputDate = try game.askDate();
    try game.startGame(inputDate);

}


