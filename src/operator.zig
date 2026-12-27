//! One station's operator session. Only the credential vault sees a persisted
//! token. In particular, never use the listener password's settings fallback.
const std = @import("std");
const sdk = @import("native_sdk");
const api = @import("api.zig");
const json = @import("json.zig");
const Text = @import("listener_time.zig").Text;
const Effects = @import("model.zig").Effects;

pub const Kind = enum { track, album, artist };
const Step = enum { idle, loading, pairing, saving, forgetting, blocking, skipping };
const PairReply = struct { token: []const u8, scopes: [][]const u8 };
const BlockReply = struct { entry: struct { type: Kind, id: []const u8 } };

// Display and submit the same snapshot even when the feed changes mid-dialog.
pub const Target = struct {
    id: Text(64) = .{},
    title: Text(512) = .{},
    artist: Text(256) = .{},
    album: Text(256) = .{},

    pub fn name(self: *const Target, kind: Kind) []const u8 {
        return switch (kind) {
            .track => self.title.slice(),
            .album => self.album.slice(),
            .artist => self.artist.slice(),
        };
    }
};

pub const Session = struct {
    target: Target = .{},
    kind: ?Kind = null,
    skip: bool = false,
    done: bool = false,
    code: sdk.canvas.TextBuffer(24) = .{},
    token: Text(128) = .{},
    status: []const u8 = "",
    step: Step = .idle,
    // Separate keys for successive operations across retunes. A late response
    // must never pair a different station or launch a skip on it.
    key: u64 = 100,
    checked: bool = false,
    persistent: bool = false,
    body: [512]u8 = undefined,

    pub fn busy(self: *const Session) bool {
        return self.step != .idle;
    }

    pub fn paired(self: *const Session) bool {
        return self.token.len != 0;
    }

    fn begin(self: *Session, step: Step) void {
        self.key = if (self.key == 999) 100 else self.key + 1;
        self.step = step;
    }

    pub fn reset(self: *Session, fx: *Effects) void {
        if (self.busy()) fx.cancel(self.key);
        self.* = .{ .key = self.key };
    }

    fn account(base: []const u8) [76]u8 {
        var digest: [32]u8 = undefined;
        std.crypto.hash.sha2.Sha256.hash(base, &digest, .{});
        return "operator-v1-".* ++ std.fmt.bytesToHex(digest, .lower);
    }

    pub fn open(self: *Session, base: []const u8, vault: bool, fx: *Effects) void {
        if (self.busy()) return;
        self.code.clear();
        self.kind = null;
        self.target = .{};
        self.done = false;
        self.status = "";
        if (self.checked or !std.mem.startsWith(u8, base, "https://")) return;
        self.checked = true;
        if (!vault) return;
        self.begin(.loading);
        self.status = "Checking secure storage…";
        fx.credentialsGet(.{ .key = self.key, .credential_key = &account(base), .on_result = Effects.credentialsMsg(.operator_vault) });
    }

    fn validToken(token: []const u8) bool {
        if (!std.mem.startsWith(u8, token, "swt_") or token.len < 20 or token.len > 128) return false;
        for (token) |c| if (!std.ascii.isAlphanumeric(c) and c != '_' and c != '-') return false;
        return true;
    }

    pub fn vaultResult(self: *Session, r: sdk.EffectCredentialsResult) void {
        if (self.key != r.key) return;
        switch (r.operation) {
            .get => {
                if (self.step != .loading) return;
                self.persistent = r.outcome == .ok or r.outcome == .miss;
                if (r.outcome == .ok and validToken(r.bytes)) self.token.set(r.bytes);
                self.status = if (self.persistent) "" else "Secure storage unavailable. Pairing will last for this session only.";
            },
            .set => {
                if (self.step != .saving) return;
                self.persistent = r.outcome == .ok;
                self.status = if (self.persistent) "Paired with this station." else "Couldn't save the token. Paired for this session only.";
            },
            .delete => {
                if (self.step != .forgetting) return;
                if (r.outcome != .ok and r.outcome != .miss)
                    self.status = "Couldn't remove the saved token. Revoke it in Admin → Connect.";
            },
        }
        self.step = .idle;
    }

    pub fn forget(self: *Session, base: []const u8, fx: *Effects) void {
        if (self.busy() or !self.paired()) return;
        @memset(&self.token.store, 0);
        self.token.len = 0;
        self.kind = null;
        self.status = "Forgot this device locally. Revoke its token in Admin → Connect.";
        if (!self.persistent) return;
        self.begin(.forgetting);
        fx.credentialsDelete(.{ .key = self.key, .credential_key = &account(base), .on_result = Effects.credentialsMsg(.operator_vault) });
    }

    pub fn pair(self: *Session, base: []const u8, fx: *Effects) void {
        if (self.busy() or self.paired()) return;
        const code = std.mem.trim(u8, self.code.text(), " \t\r\n");
        if (code.len != 6 or std.mem.indexOfNone(u8, code, "0123456789") != null) {
            self.status = "Enter the six digits from Admin → Connect.";
            return;
        }
        self.post(base, .pair, .{ .code = code, .name = "SUB/WAVE Desktop" }, fx);
        self.code.clear();
    }

    pub fn block(self: *Session, base: []const u8, skip: bool, fx: *Effects) void {
        const kind = self.kind orelse return;
        if (self.busy() or self.done or !self.paired() or self.target.id.len == 0 or self.target.name(kind).len == 0) return;
        self.skip = skip;
        self.post(base, .block, .{ .type = @tagName(kind), .trackId = self.target.id.slice() }, fx);
    }

    fn post(self: *Session, base: []const u8, action: api.OperatorAction, payload: anytype, fx: *Effects) void {
        var buf: [256]u8 = undefined;
        const url = api.operatorUrl(&buf, base, action) catch {
            self.status = "Operator access requires an HTTPS station.";
            return;
        };
        var w = std.Io.Writer.fixed(&self.body);
        std.json.Stringify.value(payload, .{}, &w) catch {
            self.status = "Couldn't prepare this request.";
            return;
        };
        var auth: [136]u8 = undefined;
        const headers = [_]std.http.Header{
            .{ .name = "content-type", .value = "application/json" },
            .{ .name = "authorization", .value = std.fmt.bufPrint(&auth, "Bearer {s}", .{self.token.slice()}) catch unreachable },
        };
        self.begin(switch (action) {
            .pair => .pairing,
            .block => .blocking,
            .skip => .skipping,
        });
        self.status = switch (action) {
            .pair => "Pairing…",
            .block => "Adding to the station blocklist…",
            .skip => "Blocked. Skipping this song…",
        };
        fx.fetch(.{
            .key = self.key,
            .method = .POST,
            .url = url,
            .headers = headers[0..if (action == .pair) @as(usize, 1) else 2],
            .body = w.buffered(),
            .timeout_ms = if (action == .skip) 35_000 else 15_000,
            .on_response = Effects.responseMsg(.operator_reply),
        });
    }

    pub fn reply(self: *Session, base: []const u8, heard: []const u8, r: sdk.EffectResponse, fx: *Effects) void {
        if (self.key != r.key) return;
        const step = self.step;
        if (step != .pairing and step != .blocking and step != .skipping) return;
        self.step = .idle;
        @memset(&self.body, 0);
        if (r.outcome != .ok or r.truncated) {
            self.status = switch (step) {
                .skipping => "Blocked. Couldn't confirm the skip.",
                .blocking => "Couldn't confirm the block. Check Library → Blocked.",
                else => "Couldn't confirm pairing. Check Admin → Connect before retrying.",
            };
            return;
        }
        if (step == .pairing) {
            if (r.status != 200) {
                self.status = switch (r.status) {
                    401 => "Code incorrect or expired. Check Admin → Connect.",
                    429 => "Too many attempts. Wait a minute and make a new code.",
                    else => "Pairing unavailable. Check that this station supports device pairing.",
                };
                return;
            }
            self.status = "Invalid pairing response. Check Admin → Connect.";
            const parsed = json.parse(PairReply, std.heap.page_allocator, r.body) catch return;
            defer parsed.deinit();
            if (!validToken(parsed.value.token)) return;
            for (parsed.value.scopes) |scope| {
                if (std.mem.eql(u8, scope, "admin")) break;
            } else {
                self.status = "Missing admin access. Revoke that device and make a new code with admin selected.";
                return;
            }
            self.token.set(parsed.value.token);
            self.status = "Paired for this session only.";
            if (self.persistent) {
                self.begin(.saving);
                self.status = "Saving pairing…";
                fx.credentialsSet(.{ .key = self.key, .credential_key = &account(base), .secret = self.token.slice(), .on_result = Effects.credentialsMsg(.operator_vault) });
            }
            return;
        }
        if (r.status == 401 or r.status == 403) {
            self.forget(base, fx);
            self.status = if (step == .skipping) "Blocked. Skip denied. Pair again with admin access." else "Access denied. Pair again with admin access.";
            return;
        }
        if (step == .skipping) {
            self.status = if (r.status == 409) "Blocked. The station declined the skip. No other song was skipped." else "Blocked. Couldn't confirm the skip.";
            if (r.status == 200) {
                const parsed = json.parse(struct { ok: bool }, std.heap.page_allocator, r.body) catch return;
                defer parsed.deinit();
                if (parsed.value.ok) self.status = "Blocked and skipped.";
            }
            return;
        }
        const kind = self.kind orelse return;
        switch (r.status) {
            201 => {
                self.status = "Couldn't confirm the block. Check Library → Blocked.";
                const parsed = json.parse(BlockReply, std.heap.page_allocator, r.body) catch return;
                defer parsed.deinit();
                const entry = parsed.value.entry;
                if (entry.type != kind or entry.id.len == 0 or (kind == .track and !std.mem.eql(u8, entry.id, self.target.id.slice()))) return;
                self.status = "Blocked for everyone on this station.";
            },
            409 => {
                self.status = "Block conflict. Check Library → Blocked.";
                const parsed = json.parse(struct { @"error": []const u8 }, std.heap.page_allocator, r.body) catch return;
                defer parsed.deinit();
                if (!std.mem.eql(u8, parsed.value.@"error", "already blocked")) return;
                self.status = "Already on the station blocklist.";
            },
            else => {
                self.status = switch (r.status) {
                    404 => "The station couldn't find this selection in its library.",
                    429 => "Too many requests. Try again later.",
                    else => "Couldn't confirm the block. Check Library → Blocked.",
                };
                return;
            },
        }
        self.done = true;
        if (!self.skip) return;
        if (!std.mem.eql(u8, heard, self.target.id.slice())) {
            self.status = "Blocked. The song changed, so nothing was skipped.";
            return;
        }
        // The server checks expectId again immediately before the actual skip.
        self.post(base, .skip, .{ .expectId = self.target.id.slice() }, fx);
    }
};
