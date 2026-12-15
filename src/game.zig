const std = @import("std");
const Event = @import("feed.zig").Event;
const Feed = @import("feed.zig").Feed;
const InputDate = @import("feed.zig").InputDate;

pub const GameState = enum {
    AskQuestion,
    GiveAnswer,
    EndGame,
};

pub const GameProperties = struct {
    quantity: usize,

};


pub const Queue = struct {
    events: [GameConstants.max_events]Event,
    idx: usize,


    pub fn init(feed: Feed, quantity: usize) Queue {
        var queue = Queue{
            .events = undefined,
            .idx = 0,
        };
        for (0..quantity) |idx| {
            queue.events[idx] = feed.events[idx];
        }

        return queue;

    }
};

pub const GameConstants = struct {
    pub const max_events: u32 = 100;
};


pub const Game = struct {
    allocator: std.mem.Allocator,
    io: std.Io,
    properties: GameProperties,
    gameState: GameState,
    score: u8,
    selectedDate: InputDate,
    queue: Queue,


    pub fn init(allocator: std.mem.Allocator, io: std.Io, properties: GameProperties) Game {
        return .{
            .allocator = allocator,
            .io = io,
            .properties = properties,
            .gameState = .EndGame,
            .score = undefined,
            .selectedDate = undefined,
            .queue = undefined,
        };
    }

    pub fn startGame(self: *Game, selectedDate: InputDate) !void {

        self.gameState = .AskQuestion;
        const feed = try Feed.getFeed(selectedDate, self.io);
        self.queue = Queue.init(feed, self.properties.quantity);
        try self.askQuestion();

    }

    pub fn endGame(self: *Game) void {
        _ = self;
    }

    pub fn askQuestion(self: *Game) !void {
        const event = self.queue.events[self.queue.idx];
        self.queue.idx += 1;
        std.debug.print("what year did {s} \n", .{event.text});

        var buf: [1024]u8 = undefined;
        var stdin = std.Io.File.stdin().reader(self.io, &buf);
        const reader = &stdin.interface;

        try std.Io.File.stdout().writeStreamingAll(self.io, "Input: ");

        const line = try reader.takeDelimiter('\n') orelse return;
        const text = std.mem.trim(u8, line, "\t\r");
        const n = try std.fmt.parseInt(i32, text, 10);
        std.debug.print("you entered {d}\n", .{n});

    }
};
