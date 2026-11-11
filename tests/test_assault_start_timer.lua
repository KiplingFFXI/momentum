local events = require('core.events');
local client = require('core.events_client');
local rules = require('data.event_rules');
local settings = { events = { enabled = true } };
local utc = 1800000000;
local count = 0;
local function eq(actual, expected, label)
    count = count + 1;
    assert(actual == expected, label .. ': ' .. tostring(actual) .. ' ~= ' .. tostring(expected));
end

local function packet(id, size, fields, flag)
    local bytes = MOCK.bytes(size);
    for _, field in ipairs(fields) do MOCK.put(bytes, field[1], field[2], field[3]); end
    local data = MOCK.packet(id, bytes);
    if flag then data[flag] = true; end
    local event = newproxy(true);
    getmetatable(event).__index = function(_, name)
        if data[name] == nil then error('Unknown native packet member: ' .. tostring(name)); end
        return data[name];
    end;
    return event;
end

local function zone_packet(id, zone, at)
    return packet(0x00A, 60, { { 4, 4, id }, { 48, 2, zone }, { 56, 4, utc + at } });
end

local function message(id, number, first)
    return packet(0x02A, 28, { { 4, 4, id }, { 8, 4, first }, { 26, 2, number + 0x8000 } });
end

local function replay(route, options)
    options = options or {};
    local origin, seal, zone, mission = unpack(route);
    local core = events.new();
    local observer = client.new(core, { memory = {}, clock = function() return utc; end });
    observer:context(1001, origin, 0, settings, true);
    if not options.missed then
        local registration = packet(0x0BF, options.size or 28, { { 6, 2, options.result or 4 },
            { 12, 4, options.seal or seal } }, options.flag);
        observer:packet(registration, 0, settings);
        if options.duplicate then observer:packet(registration, 5, settings); end
        if options.cancel then
            observer:packet(packet(0x0BF, 28, { { 6, 2, 1 }, { 12, 4, seal } }), 6, settings);
        end
    end
    observer:packet(packet(0x00B, 28, { { 4, 1, options.leave or 2 } }), 20, settings);
    local id, at = options.id or 1001, options.at or 25;
    local destination = options.zone or zone;
    if options.sample_only then observer:context(id, destination, at, settings, false);
    else observer:packet(zone_packet(id, destination, at), at, settings); end
    local text = rules.areas[destination].messages;
    local announced = options.mission or mission;
    if not options.missed_start then
        observer:packet(message(options.actor or id, text.ASSAULT_START_OFFSET + announced, announced), at, settings);
    end
    if options.warning then
        observer:packet(message(id, text.TIME_REMAINING_MINUTES, 10), at, settings);
    end
    observer:packet(message(id, text.TIME_TO_COMPLETE, options.minutes or 30), at + 1, settings);
    return core, observer, at + 1;
end

local excavation = { 61, 469, 63, 21 };
for _, route in ipairs({ excavation, { 79, 518, 69, 1 }, { 79, 521, 56, 31 },
    { 52, 419, 66, 11 }, { 52, 423, 66, 11 }, { 54, 596, 55, 41 } }) do
    local core, _, at = replay(route, { duplicate = true });
    local view = core:view(at, utc + at, settings);
    eq(view.index, route[4], 'The Runic Seal leads to its own Assault');
    eq(view.remaining, 1800 - at, 'Fresh entry counts down from registration, including cutscene and load time');
    eq(view.time_estimated, true, 'Registration-based deadline remains estimated');
    eq(core:view(at + 1, utc + at + 1, settings).remaining, 1799 - at, 'Countdown advances after entry');
end

for _, case in ipairs({
    { missed = true, label = 'Missing registration' },
    { result = 1, label = 'Failed registration' },
    { cancel = true, label = 'Cancelled registration' },
    { seal = 1, label = 'Unrelated registration' },
    { size = 27, label = 'Truncated registration' },
    { flag = 'injected', label = 'Injected registration' },
    { flag = 'blocked', label = 'Blocked registration' },
    { leave = 1, label = 'Logout' },
    { id = 2002, label = 'Different character' },
    { zone = 69, label = 'Different destination' },
    { sample_only = true, label = 'Unobserved zone transfer' },
    { at = 95, label = 'Expired registration' },
    { mission = 22, label = 'Different mission' },
    { missed_start = true, label = 'Missing commencement' },
    { actor = 0, label = 'Missing commencement owner' },
    { minutes = 0, label = 'Zero duration' },
}) do
    local core, _, at = replay(excavation, case);
    eq(core:view(at, utc + at, settings).remaining, nil, case.label .. ' leaves the deadline unknown');
end

local core, observer, at = replay(excavation, { warning = true });
eq(core:view(at, utc + at, settings).remaining, 599, 'The entry estimate preserves an already observed warning');
core, observer, at = replay(excavation);
local text = rules.areas[63].messages;
local restored = events.new();
restored:context(1001, 63, at + 10, utc + at + 10, false);
eq(restored:restore(core:export(utc + at), utc + at + 10), true, 'The entry estimate can be restored');
eq(restored:resume_run(63, at + 10, utc + at + 10, true), true, 'A reload resumes the known Assault');
eq(restored:view(at + 10, utc + at + 10, settings).remaining, 1790 - at, 'Reload keeps the original estimated deadline');
observer:packet(message(1001, text.TIME_REMAINING_MINUTES, 10), 1200, settings);
eq(core:view(1200, utc + 1200, settings).remaining, 600, 'A later Assault warning refines the estimate');
observer:packet(message(1001, text.TIME_TO_COMPLETE, 30), 1210, settings);
eq(core:view(1210, utc + 1210, settings).remaining, 590, 'Repeated advertised limit cannot restart the run');
observer:packet(message(1001, text.RUNE_UNLOCKED_POS, 0), 1211, settings);
eq(core:view(1211, utc + 1211, settings).status, 'Rune ready', 'Unlocking the Rune still permits timer updates');
observer:packet(message(1001, text.TIME_REMAINING_SECONDS, 60), 1740, settings);
eq(core:view(1740, utc + 1740, settings).remaining, 60, 'Time still updates until players claim the clear');
observer:packet(message(1001, text.ASSAULT_POINTS_OBTAINED, 200), 1741, settings);
observer:packet(message(1001, text.TIME_REMAINING_SECONDS, 30), 1770, settings);
local finished = core:view(1770, utc + 1770, settings);
eq(finished.remaining, nil, 'Genuine late warning after the clear cannot restore the timer');
eq(require('ui.events').summary(finished):find('Time left: --', 1, true) ~= nil, true, 'A finished estimate is copied without a tilde');

core, _, at = replay(excavation);
core:points(200, at, utc + at);
local saved = core:export(utc + 1720);
local function reconnect()
    local resumed = events.new();
    resumed:context(1001, 0, 1725, utc + 1725, false);
    eq(resumed:restore(saved, utc + 1725), true, 'Recent save makes the Assault available for recovery');
    return resumed, client.new(resumed, { memory = {}, clock = function() return utc; end });
end
local resumed, reconnect_observer = reconnect();
reconnect_observer:packet(zone_packet(1001, 63, 1725), 1725, settings);
reconnect_observer:packet(message(1001, text.TIME_REMAINING_SECONDS, 60), 1726, settings);
local view = resumed:view(1726, utc + 1726, settings);
eq(view.points, 200, 'Early warning retains restored run data');
eq(view.remaining, 60, 'Early warning updates the restored deadline');
reconnect_observer:sample({ valid = true, id = 1001, zone = 63 }, 1727, settings);
eq(resumed:view(1727, utc + 1727, settings).remaining, 59, 'The first sample keeps the newer deadline');

resumed, reconnect_observer = reconnect();
reconnect_observer:context(1001, 61, 1725, settings, false);
reconnect_observer:packet(packet(0x0BF, 28, { { 6, 2, 4 }, { 12, 4, 469 } }), 1726, settings);
reconnect_observer:packet(zone_packet(1001, 63, 1746), 1746, settings);
reconnect_observer:packet(message(1001, text.ASSAULT_START_OFFSET + 21, 21), 1746, settings);
reconnect_observer:packet(message(1001, text.TIME_TO_COMPLETE, 30), 1747, settings);
reconnect_observer:sample({ valid = true, id = 1001, zone = 63 }, 1747, settings);
view = resumed:view(1747, utc + 1747, settings);
eq(view.points, 0, 'A new registration never picks up the old run totals');
eq(view.remaining, 1779, 'A new registration starts its own countdown');

return { count = count };
