local events = require('core.events');
local rules = require('data.event_rules');
local history = require('ui.history');
local count = 0;
local function eq(actual, expected, label)
    count = count + 1;
    assert(actual == expected, label .. ': ' .. tostring(actual) .. ' ~= ' .. tostring(expected));
end
local zone, index;
for candidate, area in pairs(rules.areas) do
    for battle, info in pairs(area.battles or {}) do
        if info.kind == 'bcnm' then zone, index = candidate, battle; break; end
    end
    if zone then break; end
end
assert(zone, 'Battlefield fixture');
local utc, settings = 1800000000, { events = { enabled = true } };
local source = events.new();
source:context(1001, zone, 0, utc, true);
source:begin(zone, index, 0, utc, false);
source:timer(301, 0, utc, false);
local saved = source:export(utc);
saved.current.previous_remaining = {};
local restored = events.new();
restored:context(1001, zone, 1, utc + 1, false);
eq(restored:restore(saved, utc + 1), true, 'Recent saved fight is available for a matching battlefield');
eq(restored:resume_run(zone, 1, utc + 1, true), true, 'Saved transient alert state does not discard a known countdown');
local safe, alerts = pcall(restored.take_alerts, restored, 1, utc + 1, settings);
eq(safe, true, 'Saved transient alert values cannot crash the next frame');
eq(#alerts, 0, 'Resuming a fight does not replay a time warning');
eq(restored:view(1, utc + 1, settings).remaining, 300, 'Resume keeps the original countdown deadline');
local warning = events.new();
warning:context(1001, zone, 0, utc, false);
eq(warning:restore(saved, utc), true, 'Save above the warning threshold can be restored');
eq(warning:resume_run(zone, 0, utc, true), true, 'Resume above threshold keeps the timer');
eq(#warning:take_alerts(0, utc, settings), 0, 'Resuming above the threshold is quiet');
local before_warning = warning.revision;
local crossed = warning:take_alerts(1, utc + 1, settings)[1];
eq(crossed and crossed.id, 'event_time', 'A future warning still fires after reload');
eq(warning.revision > before_warning, true, 'The warning is marked for persistence');
local warned_save = warning:export(utc + 1);
local warned = events.new();
warned:context(1001, zone, 1, utc + 1, false);
eq(warned:restore(warned_save, utc + 1), true, 'Previously warned fight can be restored');
eq(warned:resume_run(zone, 1, utc + 1, true), true, 'Previously warned fight can resume');
warned:timer(301, 1, utc + 1, false);
eq(#warned:take_alerts(1, utc + 1, settings), 0, 'New timing above the threshold is quiet');
eq(#warned:take_alerts(2, utc + 2, settings), 0, 'A saved warning is not repeated after a correction');
for _, won in ipairs({ true, false }) do
    local ended = events.new();
    ended:context(1001, zone, 0, utc, true);
    ended:begin(zone, index, 0, utc, false);
    ended:timer(900, 0, utc, true);
    ended:outcome(won, 1, utc + 1);
    eq(ended:timer(600, 2, utc + 2, true), false, 'Late warnings cannot restart a finished run');
    eq(ended:view(2, utc + 2, settings).remaining, nil, 'Finished runs keep their countdown cleared');
end
for _, field in ipairs({ 'time_limit', 'floor' }) do
    local bad = history.copy(saved);
    bad.current[field] = {};
    local tracker = events.new();
    tracker:context(1001, zone, 1, utc + 1, false);
    eq(tracker:restore(bad, utc + 1), true, 'Other saved history is available with an invalid optional run field');
    eq(tracker:resume_run(zone, 1, utc + 1, true), false, 'Invalid ' .. field .. ' cannot enter the live HUD');
    eq(tracker:view(1, utc + 1, settings).active, false, 'Invalid run stays inactive');
end
return { count = count };
