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
    len: usize,


    pub fn init(feed: Feed, quantity: usize) Queue {
        var queue = Queue{
            .events = undefined,
            .len = 0,
        };

        for (feed.events) |event| {
            if (queue.len == @min(quantity, queue.events.len)) break;
            if (!queue.isSuitable(event)) continue;


            queue.events[queue.len] = event;
            queue.len += 1;
        }
        return queue;


    }

    pub fn isSuitable(self: Queue, event: Event) bool {
        const eventYear = event.year orelse return false;
        for (self.events[0..self.len]) |queueEvent| {
            const queueYear = queueEvent.year orelse return false;
            if (@max(eventYear, queueYear) - @min(eventYear, queueYear) < GameConstants.min_year_deviation) return false;
        }
        return true;
    }

    

    
};

pub const GameConstants = struct {
    pub const max_events: u32 = 100;
    pub const current_year: u32 = 2026;
    pub const min_year_deviation: u32 = 100;
};


pub const Game = struct {
    allocator: std.mem.Allocator,
    io: std.Io,
    feedArena: std.heap.ArenaAllocator,
    properties: GameProperties,
    gameState: GameState,
    score: u32,
    queue: Queue,


    pub fn init(allocator: std.mem.Allocator, io: std.Io, properties: GameProperties) Game {
        return .{
            .allocator = allocator,
            .io = io,
            .feedArena = std.heap.ArenaAllocator.init(std.heap.page_allocator),
            .properties = properties,
            .gameState = .EndGame,
            .score = undefined,
            .queue = undefined,
        };
    }

    pub fn startGame(self: *Game, selectedDate: InputDate) !void {

        self.gameState = .AskQuestion;
        const feed = try Feed.getFeed(selectedDate, self.feedArena.allocator(), self.io);
        self.queue = Queue.init(feed, self.properties.quantity);
        self.score = 0;

        for (0..self.properties.quantity) |idx| {

            try self.askQuestion(idx);
        }

    }

    pub fn endGame(self: *Game) void {
        _ = self;
    }

    pub fn askQuestion(self: *Game, idx: usize) !void {
        const event = self.queue.events[idx];

        std.debug.print("{s} \n", .{event.text});

        const inputYear = try self.receiveIntInput();
        const realYear = event.year orelse return error.NotFound;
        const score = getScore(inputYear, @intCast(realYear));
        self.score += score;
        std.debug.print("the actual year was {} \n", .{realYear});
        std.debug.print("score: {}, total score: {} \n", .{score, self.score});
        std.debug.print("\n \n", .{});

        

    }

    pub fn receiveIntInput(self: *Game) !u32 {
        var buf: [1024]u8 = undefined;
        var stdin = std.Io.File.stdin().reader(self.io, &buf);
        const reader = &stdin.interface;

        while (true) {
                
            const line = try reader.takeDelimiter('\n') orelse return error.NotFound;
            const text = std.mem.trim(u8, line, "\t\r");
            const n = std.fmt.parseInt(u32, text, 10) catch {
                try std.Io.File.stdout().writeStreamingAll(self.io, "enter whole number");
                continue;

            };


            return n;

        }
    }

    pub fn getScore(input_year: u32, real_year: u32) u32 {
        return @max(input_year, real_year) - @min(real_year, input_year);
    }

    pub fn askDate(self: *Game) !InputDate {
        std.debug.print("input day: ", .{});
        const day = try self.receiveIntInput();

        std.debug.print("\n input month: ", .{});
        const month = try self.receiveIntInput();
        std.debug.print("\n \n", .{});


        return .init(@intCast(day), @intCast(month));
    }

};
