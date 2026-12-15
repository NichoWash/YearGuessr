const std = @import("std");
const Io = std.Io;
const Client = std.http.Client;
const Server = std.http.Server;
const Random = std.Random;


pub const Event = struct {
    text: []const u8,
    year: ?i32 = null,

};

pub const Feed = struct {
    events: []const Event,

    pub fn getFeed(inputDate: InputDate, allocator: std.mem.Allocator, io: std.Io) !Feed {


        var textBuf: [5]u8 = undefined;
        const text = try inputDate.getString(&textBuf);



        var client: Client = .{
            .allocator = allocator,
            .io = io,
        };

        defer client.deinit();

        var body: std.Io.Writer.Allocating = .init(allocator);

        var urlBuf: [128]u8 = undefined;

        const url: []u8 = try std.fmt.bufPrint(&urlBuf,"https://en.wikipedia.org/api/rest_v1/feed/onthisday/events/{s}", .{text});

        const result = try client.fetch(
            .{
                .location = .{ .url = url },
                .headers = .{ .user_agent = .{ .override = "OnThisDayLearner/0.1 (your-email@example.com)" } },
                .response_writer = &body.writer,

            });

        if (result.status != .ok) {
            std.debug.print("http error", .{});
        }

        var feed = try std.json.parseFromSliceLeaky(Feed ,  allocator, body.written(), .{
            .ignore_unknown_fields = true,
        });
        try feed.shuffle(allocator, io);

        return feed;

    }

    pub fn shuffle(self: *Feed, allocator: std.mem.Allocator, io: std.Io) !void {
        const shuffled = try allocator.dupe(Event, self.events);
        const source: std.Random.IoSource = .{ .io = io, };
        const random = source.interface();

        random.shuffle(Event, shuffled);

        self.events = shuffled;
    }

};

pub const InputDate = struct {
    day: u8,
    month: u8,

    pub fn init(day: u8, month: u8) InputDate {
        const unfilteredDate = InputDate{
            .day = day,
            .month = month,
        };
        return unfilteredDate.filter();
    }

    pub fn getString(self: InputDate, buf: []u8) ![]const u8 {
        return std.fmt.bufPrint(buf, "{d:0>2}/{d:0>2}", .{ self.month, self.day });
    }

    pub fn filter(self: InputDate) InputDate {
        var date = InputDate{ .month = 1, .day = 1};

        if (self.month > 12) {
            std.debug.print("month is bigger than 12 and {}", .{self.month});
            date.month = 12;
        } else date.month = self.month;

        
        const daysInMonths = [12] u8{
            31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31,
        };

        if (self.day > daysInMonths[self.month]) {
            std.debug.print("day is bigger than alotted {}", .{self.day});
            date.day = daysInMonths[self.month];
        } else date.day = self.day;

        return date;
    }
};


pub const Seed = enum(u8) {
    _,

    pub fn getRandomSeed() Seed {
        const random = std.Random.init(u8);
        const seed = random.int(u8);
        return @enumFromInt(seed);
    }
};


