local imgui = require('imgui');
local bit = require('bit');
local layout = require('ui.layout');
local readouts = require('ui.readouts');
local theme = require('ui.theme');
local fonts = require('ui.fonts');
local bitmap_text = require('ui.bitmap_text');
local client_skin = require('ui.client_skin');
local job_icons = require('ui.job_icons');
local hud = {};
local gesture;
local hover_id, hover_since, hover_updated, hover_title, hover_value, hover_help;
local hover_flags = bit.bor(ImGuiHoveredFlags_AnyWindow, ImGuiHoveredFlags_AllowWhenBlockedByPopup,
    ImGuiHoveredFlags_AllowWhenBlockedByActiveItem);

local function inside(rect, x, y)
    return x >= rect.x and x < rect.x + rect.width and y >= rect.y and y < rect.y + rect.height;
end

local function text_size(settings, height)
    local gap = theme.gauge_art(settings.style.preset) and settings.style.fill_style == 'rail'
        and settings.display.show_fill and 5 or 4;
    return math.floor(math.min(settings.style.font_size + 0.5, math.max(8, height - gap)));
end

local function text_height(settings, height)
    if settings.style.fill_style == 'rail' and settings.display.show_fill then
        return height - (theme.gauge_art(settings.style.preset) and 4 or 3);
    end
    return height;
end

local function ink_bounds(face, size)
    return math.floor(face.ink_top * size / 16 + 0.5), math.floor(face.ink_bottom * size / 16 + 0.5);
end

local function bitmap_shadow(style, face)
    return style.text_shadow and not face.has_shadow and 1 or 0;
end

local function bar_font(settings, height)
    local style = settings.style;
    local size = text_size(settings, height);
    local face = style.sharp_client_text and bitmap_text.face(style.font);
    if face then
        -- Keep the glyphs and any added shadow above the progress rail.
        local room = math.floor(text_height(settings, height)) - 2 - bitmap_shadow(style, face);
        local native_size = math.floor((style.font_size + 8) / 16) * 16;
        if native_size > 0 and math.abs(style.font_size - native_size) <= 3 then
            local top, bottom = ink_bounds(face, native_size);
            if bottom - top <= room then return false, native_size, face, top, bottom; end
        end
        while size >= 8 do
            local top, bottom = ink_bounds(face, size);
            if bottom - top <= room then return false, size, face, top, bottom; end
            size = size - 1;
        end
        size = text_size(settings, height);
    end
    return fonts.push_bar(style.font, size);
end

-- Ashita maps a draw-command clip to a whole-pixel viewport.
local function clip_pixels(list, left, top, right, bottom)
    list:PushClipRect({ math.floor(left), math.floor(top) }, { math.ceil(right), math.ceil(bottom) }, true);
end

local render_cache = setmetatable({}, { __mode = 'k' });
local last_context = setmetatable({}, { __mode = 'k' });
local last_render = setmetatable({}, { __mode = 'k' });
local last_drawn = setmetatable({}, { __mode = 'k' });
local measurements, measurement_order = {}, {};

local function measurer(settings, size, face)
    local key = tostring(face or imgui.GetFont()) .. ':' .. settings.style.font .. ':' .. tostring(size);
    local bucket = measurements[key];
    if not bucket then
        if #measurement_order >= 4 then measurements[table.remove(measurement_order, 1)] = nil; end
        bucket = { count = 0, values = {} };
        measurements[key], measurement_order[#measurement_order + 1] = bucket, key;
    end
    return function(text)
        local width = bucket.values[text];
        if width == nil then
            if bucket.count >= 512 then bucket.values, bucket.count = {}, 0; end
            width = face and bitmap_text.measure(face, text, size) or imgui.CalcTextSize(text);
            bucket.values[text], bucket.count = width, bucket.count + 1;
        end
        return width;
    end, key;
end

local function parts_for(settings, view, height, sample)
    local font_size = text_size(settings, height);
    local items = readouts.cached(settings, view, sample);
    local has_job, has_status = false, false;
    local keys = { tostring(height), tostring(font_size), tostring(view.job), tostring(sample), tostring(view.paused),
        settings.display.label_position, settings.display.label_divider, settings.display.divider, tostring(settings.display.spacing) };
    for _, item in ipairs(items) do
        has_job, has_status = has_job or item.id == 'job', has_status or item.id == 'status';
        keys[#keys + 1] = tostring(settings.display.dividers[item.id]);
    end
    local texture = view.valid and view.job and has_job and job_icons.texture(view.job) or nil;
    keys[#keys + 1] = tostring(texture);
    local key = table.concat(keys, '\1');
    local slots = render_cache[settings];
    if not slots then slots = {}; render_cache[settings] = slots; end
    local slot = sample and 'sample' or 'live';
    local entry = slots[slot];
    if entry and entry.items == items and entry.key == key then return entry; end
    local parts = layout.segments(items, settings.display);
    if texture then
        for _, part in ipairs(parts) do
            if part.id == 'job' and part.role == 'text' then
                part.icon, part.icon_width, part.icon_gap = texture, math.min(font_size + 2, math.max(8, height - 4)), 4;
                part.text = readouts.job_text(view, settings.display, true);
                break;
            end
        end
    end
    if sample then table.insert(parts, 1, { text = 'SAMPLE  ', role = 'warning', id = 'sample' });
    elseif view.paused and not has_status then table.insert(parts, 1, { text = 'PAUSED  ', role = 'warning', id = 'paused' }); end
    entry = { key = key, items = items, parts = parts };
    slots[slot] = entry;
    return entry;
end

local function arranged(settings, view, height, sample, width, measure, font_key)
    local entry = parts_for(settings, view, height, sample);
    local display = settings.display;
    local keys = { font_key, tostring(width), tostring(display.groups_enabled), tostring(display.priority_overflow), display.alignment };
    local any_pinned = false;
    for _, pinned in pairs(display.pinned or {}) do any_pinned = any_pinned or pinned; end
    keys[#keys + 1] = tostring(any_pinned);
    for _, part in ipairs(entry.parts) do
        keys[#keys + 1] = tostring((display.groups or {})[part.id]);
        keys[#keys + 1] = tostring((display.priorities or {})[part.id]);
        keys[#keys + 1] = tostring((display.pinned or {})[part.id]);
    end
    local key = table.concat(keys, '\1');
    if entry.arrangement_key ~= key then
        local hidden;
        entry.segments, entry.overflow, hidden = layout.arrange(entry.parts, width, measure, display);
        local omitted = {}; for _, id in ipairs(hidden) do omitted[id] = true; end
        entry.hidden = {};
        for _, item in ipairs(entry.items) do if omitted[item.id] then entry.hidden[#entry.hidden + 1] = item; end end
        entry.arrangement_key = key;
    end
    return entry;
end

local function content_width(settings, view, height, sample)
    if not settings.display.show_text then return settings.bar.width; end
    local pushed, size, face = bar_font(settings, height);
    local measure, font_key = measurer(settings, size, face);
    local entry = parts_for(settings, view, height, sample);
    if entry.width_font ~= font_key then
        local width = 18;
        for _, part in ipairs(entry.parts) do width = width + measure(part.text) + (part.gap or 0) + (part.icon_width or 0) + (part.icon_gap or 0); end
        entry.width, entry.width_font = math.ceil(width), font_key;
    end
    fonts.pop(pushed);
    return entry.width;
end

local function held_rectangle(rect, context)
    if rect.hidden then return rect; end
    rect.anchor, rect.frozen = nil, true;
    local chat = context and context.chat;
    for _, other in ipairs(context and context.chat_windows or chat and chat.windows or {}) do
        if other.index == 2 and type(other.x) == 'number' and type(other.y) == 'number'
            and type(other.width) == 'number' and type(other.height) == 'number'
            and other.width > 0 and other.height > 0 and other.x < rect.x + rect.width and other.y < rect.y + rect.height
            and other.x + other.width > rect.x and other.y + other.height > rect.y then
            return { hidden = true, frozen = true, reason = 'Waiting for space outside your second chat window.' };
        end
    end
    return rect;
end

function hud.bounds(settings, view, context)
    local display = imgui.GetIO().DisplaySize;
    local mode = settings.visibility.mode;
    local keep_visible = mode == 'keep' or mode == 'always';
    local chat = context and context.chat;
    local live_chat = chat and context.chat_visible ~= false and (not context.chat_checked or context.chat_visible == true);
    local held = settings.bar.docked and keep_visible and not live_chat;
    local previous = held and last_drawn[settings.bar];
    if previous then
        local width = math.min(previous.width, math.max(1, display.x));
        local requested_height = settings.bar.height ~= previous.height_setting and settings.bar.height or previous.height;
        local height = math.min(math.max(1, requested_height), math.max(1, display.y));
        return held_rectangle({ x = layout.clamp(previous.x, 0, display.x - width), y = layout.clamp(previous.y, 0, display.y - height),
            width = width, height = height }, context);
    end
    local desired;
    if (not settings.bar.docked or settings.bar.chat_alignment == 'center' or keep_visible and not chat) and settings.bar.auto_width then
        desired = function(height) return content_width(settings, view, height, context and context.preview); end;
    end
    local rect = layout.rect(settings.bar, display.x, display.y, chat, desired, keep_visible);
    return held and held_rectangle(rect, context) or rect;
end

function hud.reset_chat_anchor()
    last_drawn = setmetatable({}, { __mode = 'k' });
    last_context = setmetatable({}, { __mode = 'k' });
    gesture = nil;
end

function hud.place(settings, view, context, mode)
    if mode ~= 'free' and mode ~= 'top' and mode ~= 'bottom' then return false; end
    gesture = nil;
    if mode == 'free' then
        -- Before the first draw, keep the saved position without measuring fonts or icons.
        if not (context and context.before_startup) then layout.detach(settings.bar, hud.bounds(settings, view, context)); end
        settings.bar.docked, settings.bar.snap, settings.bar.auto_width, settings.bar.locked = false, false, false, false;
    else
        settings.bar.docked, settings.bar.snap, settings.bar.anchor = true, true, mode;
    end
    return true;
end

local function paint(settings, view, rect, sample, mouse_x, mouse_y, report_font)
    local style, colors = settings.style, settings.style.colors;
    local list = imgui.GetWindowDrawList();
    local gauge_art = theme.gauge_art(style.preset);
    local corner = math.min(style.rounding, rect.height / 2);
    local a, b = { rect.x, rect.y }, { rect.x + rect.width, rect.y + rect.height };
    if not gauge_art or not client_skin.background(list, settings, rect) then
        list:AddRectFilled(a, b, theme.u32(colors.background, style.opacity), corner);
    end
    local rail = style.fill_style == 'rail';
    local rail_space = gauge_art and 4 or 3;
    if settings.display.show_fill then
        local inset = rail and math.min(math.max(6, corner), rect.width / 2) or 0;
        local track_x, track_width = rect.x + inset, math.max(0, rect.width - inset * 2);
        local track_y = rect.y + (rail and math.max(0, rect.height - rail_space) or 0);
        local track_height = rail and math.min(rail_space - 1, rect.height) or rect.height;
        local percent, merit_fill = view.valid and view.percent, view.mode == 'lp';
        if settings.modes and settings.modes.active == 'farming' then
            local selected = view.farming and view.farming.selected;
            percent = settings.farming and settings.farming.goal_fill and selected and selected.goal_fraction or nil;
            merit_fill = false;
        end
        local dyna = view.dynamis;
        if settings.dynamis and settings.dynamis.layout_active then
            local duration = dyna and dyna.active and dyna.end_time and dyna.start_time and dyna.end_time - dyna.start_time;
            percent = duration and duration > 0 and dyna.remaining and dyna.remaining / duration or nil;
            merit_fill = false;
        end
        if settings.events and settings.events.active_kind then
            local event = view.events or {};
            local duration = event.time_limit or event.duration;
            percent = event.active and duration and duration > 0 and event.remaining and event.remaining / duration or nil;
            merit_fill = false;
        end
        local fraction = percent and layout.clamp(percent, 0, 1) or 0;
        local fill = merit_fill and colors.lp_fill or colors.fill;
        local drawn = gauge_art and rail and client_skin.rail(list,
            { x = track_x, y = track_y, width = track_width, height = track_height },
            fraction, fill, colors.divider, style.fill_direction, gauge_art);
        if not drawn then
            if rail then
                list:AddRectFilled({ track_x, track_y }, { track_x + track_width, track_y + track_height }, theme.u32(colors.divider, 0.5), 1);
            end
            if fraction > 0 then
                local left = style.fill_direction == 'left' and track_x + track_width * (1 - fraction) or track_x;
                local right = style.fill_direction == 'left' and track_x + track_width or track_x + track_width * fraction;
                if right > left then
                    list:AddRectFilled({ left, track_y }, { right, track_y + track_height },
                        theme.u32(fill, rail and 1 or 0.25), math.min(rail and 1 or corner, (right - left) / 2));
                end
            end
        end
    end
    if style.border and (not gauge_art or not client_skin.border(list, settings, rect)) then
        list:AddRect(a, b, theme.u32(colors.border), corner, 0, 1);
    end
    local info = { overflow = false, hidden_count = 0, hidden_readouts = {}, bar_width = rect.width };
    if not settings.display.show_text and not view.notice then return false, mouse_x and 'progress' or nil, info; end
    local pushed, font_size, face, ink_top, ink_bottom = bar_font(settings, rect.height);
    if report_font and settings.display.show_text then
        info.font_size = font_size;
        info.font_selected = style.font;
        info.font_name = face and face.name or fonts.effective_name(style.font);
        info.font_sharp = face ~= nil;
        info.font_sharp_selected = style.sharp_client_text and fonts.is_client(style.font);
        if info.font_sharp_selected and not face then
            info.font_sharp_limited = bitmap_text.face(style.font) ~= nil;
        end
    end
    local measure, font_key = measurer(settings, font_size, face);
    local entry = settings.display.show_text and arranged(settings, view, rect.height, sample, math.max(0, rect.width - 18), measure, font_key) or nil;
    local segments, overflow = entry and entry.segments or {}, entry and entry.overflow or false;
    info.overflow, info.hidden_readouts = overflow, entry and entry.hidden or {};
    info.hidden_count = #info.hidden_readouts;
    local content_height = text_height(settings, rect.height);
    local x, y = rect.x + 9, math.floor(rect.y + (content_height - font_size) / 2);
    if face then
        local ink_height = ink_bottom - ink_top + bitmap_shadow(style, face);
        y = math.floor(rect.y + (content_height - ink_height) / 2) - ink_top;
    end
    local notice = view.notice and type(view.notice.text) == 'string' and not sample;
    if notice then
        list:AddRect({ rect.x + 1, rect.y + 1 }, { rect.x + rect.width - 1, rect.y + rect.height - 1 }, theme.u32(colors.warning), math.max(0, corner - 1), 0, 1);
    end
    local chain_left, chain_right;
    local hovered = not settings.display.show_text and mouse_x and 'progress' or nil;
    local chain_ending = view.valid and view.chain_source == 'local'
        and type(view.chain_left) == 'number' and view.chain_left > 0 and view.chain_left < 10;
    clip_pixels(list, rect.x + 2, rect.y + 1, rect.x + rect.width - 2, rect.y + rect.height - 1);
    for _, segment in ipairs(segments) do
        x = rect.x + 9 + (segment.offset or 0) + (segment.gap or 0);
        local segment_left = x;
        if segment.id == 'chain' and segment.role ~= 'divider' then chain_left = chain_left or x; end
        if segment.icon then
            local icon_y = rect.y + math.max(1, math.floor((content_height - segment.icon_width) / 2));
            list:AddImage(segment.icon, { x, icon_y }, { x + segment.icon_width, icon_y + segment.icon_width });
            x = x + segment.icon_width + segment.icon_gap;
        end
        local color = segment.role ~= 'label' and segment.role ~= 'divider' and settings.display.colors[segment.id] or nil;
        color = color or colors[segment.role] or colors.text;
        if chain_ending and segment.id == 'chain_time' and segment.role == 'chain' then color = colors.chain_ending; end
        local function text(value, tint)
            local pixel_x = math.floor(x + 0.5);
            if face then
                bitmap_text.draw(list, face, value, pixel_x, y, font_size, tint, style.text_shadow);
            else
                if style.text_shadow then list:AddText(imgui.GetFont(), font_size, { pixel_x + 1, y + 1 }, imgui.col32(220, 0, 0, 0), value); end
                list:AddText(imgui.GetFont(), font_size, { pixel_x, y }, theme.u32(tint), value);
            end
            x = x + measure(value);
        end
        local start = x;
        if segment.id == 'chain' and segment.role == 'chain' then
            local value, bonus = segment.text:match('^(%d+)( .+)$');
            if value then text(value, color); text(bonus, colors.label); else text(segment.text, color); end
        else
            text(segment.text, color);
        end
        x = start + measure(segment.text);
        if mouse_x and segment.role ~= 'divider' and mouse_x >= math.max(rect.x + 2, segment_left)
            and mouse_x < math.min(rect.x + rect.width - 2, x)
            and mouse_y >= rect.y + 1 and mouse_y < rect.y + content_height then hovered = segment.id; end
        if segment.id == 'chain' and segment.role ~= 'divider' then chain_right = x; end
    end
    if settings.display.chain_strip and view.valid and chain_left and chain_right
        and view.chain_source == 'local'
        and type(view.chain_left) == 'number' and view.chain_left >= 0 and view.chain_left < math.huge
        and type(view.chain_window) == 'number' and view.chain_window > 0 and view.chain_window < math.huge then
        local fraction = layout.clamp(view.chain_left / view.chain_window, 0, 1);
        if fraction > 0 then
            list:AddRectFilled({ chain_left, rect.y + 1 }, { chain_left + (chain_right - chain_left) * fraction, rect.y + 2 },
                theme.u32(colors.chain, 0.45), 0.5);
        end
    end
    if notice then
        local size = math.min(8, font_size);
        local notice_x, notice_y = math.floor(rect.x + 2.5), math.floor(rect.y + (content_height - size) / 2);
        if face then bitmap_text.draw(list, face, '!', notice_x, notice_y, size, colors.warning);
        else list:AddText(imgui.GetFont(), size, { notice_x, notice_y }, theme.u32(colors.warning), '!'); end
        if mouse_x and mouse_x >= rect.x + 1 and mouse_x < rect.x + 8 and mouse_y >= rect.y and mouse_y < rect.y + rect.height then hovered = 'notice'; end
    end
    list:PopClipRect();
    fonts.pop(pushed);
    return overflow, hovered, info;
end

local function tooltip(settings, view, id, info)
    if id == 'overflow' then
        info = info or last_render[settings];
        local lines = {};
        for _, item in ipairs(info and info.hidden_readouts or {}) do
            local definition = readouts.definition(item.id);
            local label = item.label ~= '' and item.label or definition and definition.name or item.id;
            lines[#lines + 1] = label .. ': ' .. item.value;
        end
        return 'More readings', table.concat(lines, '\n'), 'These readings do not fit on the bar. Make the bar wider or choose fewer readings in Display.';
    elseif id == 'notice' then
        return 'Alert', view.notice and view.notice.text or '', 'This alert appears briefly on the bar. Choose which alerts to show or play a sound for in Alerts.';
    elseif id == 'sample' then
        return 'Preview', 'Example values', 'These example values let you try the layout before using it for your session.';
    elseif id == 'paused' then
        return 'Session paused', 'Paused', 'Session gains, gil changes, and session time are paused. Current gil and bag space keep updating. EXP chain, food, Dedication, EXP ring recast, zone and event timers keep running. Event drops still count. Choose Resume session to keep counting.';
    end
    if id == 'progress' and not settings.display.show_text then
        if settings.events and settings.events.active_kind then id = 'event_time';
        elseif settings.dynamis and settings.dynamis.layout_active then id = 'dyna_time';
        elseif settings.modes and settings.modes.active == 'farming' then id = 'farm_goal'; end
    end
    local definition = readouts.definition(id);
    if not definition then return nil; end
    local value = '--';
    for _, item in ipairs(readouts.cached(settings, view)) do
        if item.id == id then value = item.value; break; end
    end
    if not settings.display.show_text then value = readouts.value(id, view, settings) or '--'; end
    local title, help = definition.name, definition.help;
    if not view.valid and readouts.needs_character(id) then
        return title, value, 'Waiting for your character information. -- means this amount is not known yet.';
    end
    if id == 'zone_time' then
        help = view.events and view.events.zone_partial and 'Momentum loaded during this visit. ~ shows only the time observed since loading. Leaving and returning starts a new visit. Session reset and pause leave this running.' or definition.help;
    elseif id == 'rate' or id == 'exp_rate' or id == 'lp_rate' or id == 'merit_rate' then
        local unit = id == 'exp_rate' and 'EXP' or (id == 'lp_rate' or id == 'merit_rate') and 'LP' or view.mode == 'lp' and 'LP' or 'EXP';
        title = id == 'merit_rate' and 'Merit points per hour' or unit .. '/HR';
        help = settings.tracking.rate_basis == 'net'
            and 'EXP/LP kept counts the points you kept. EXP lost on death, recovered from Raise, and other EXP changes affect this rate.'
            or 'EXP/LP received counts the EXP or LP awarded by the game. EXP recovered from Raise does not count. Points lost because you were capped still count.';
        help = help .. ' Any Level Sync penalty is already included. Do not subtract it again.';
        if id == 'merit_rate' then help = help .. ' Every 10,000 LP is worth one merit point.'; end
        help = help .. (settings.tracking.window == 0 and ' This uses the whole session.'
            or ' This uses the last ' .. readouts.format_time(settings.tracking.window) .. ' of session time. Paused time does not count.');
        help = help .. ' Change EXP/HR time period or Rate calculation in Tracking.';
        if view.collecting then help = help .. ' The rate appears after 60 seconds of session time.'; end
        if view.paused then help = help .. ' This session is paused.'; end
    elseif id == 'remaining' then
        title = view.mode == 'lp' and 'LP to next merit point' or (view.level or 0) >= 75 and 'EXP buffer remaining' or 'EXP to next level (TNL)';
        help = view.mode == 'lp' and (view.lp and view.lp.blocked and 'Your stored merit points are full. Spend at least one to earn another merit point.'
            or 'This is the LP needed for your next merit point. Every 10,000 LP earns one merit point when you have room for it.')
            or (view.level or 0) >= 75 and 'This is the EXP needed to fill your level 75 EXP buffer. Level 75 is the cap, so it does not lead to another level.'
            or 'This is the EXP needed for your next job level. Level Sync does not change how much EXP you need.';
        if view.capped then help = help .. ' Your EXP or LP bar is full.'; end
    elseif id == 'sync' then
        if view.sync_active == false then
            help = 'Level Sync is off.';
        elseif view.sync_active then
            help = 'Your normal job level is ' .. readouts.format_number(view.level) .. '. Your synced level is '
                .. readouts.format_number(view.sync_level or view.effective_level) .. '.';
            help = help .. ' The level difference is ' .. readouts.format_number(view.sync_gap) .. ' levels.';
            help = help .. ' EXP/HR already includes any penalty. Do not subtract it again. Open Details to try a Level Sync penalty estimate.';
        else
            help = 'Momentum does not know whether Level Sync is active yet. This will update when your character information is available.';
        end
    elseif id == 'chain_time' then
        if view.chain_source == 'local' then
            if type(view.chain_left) == 'number' and view.chain_left >= 0 and view.chain_left < math.huge then
                title = 'EXP chain timer (estimated)';
                help = 'This timer uses Phoenix EXP chain rules. ~ means it is estimated. When the defeated monster\'s level is unknown, Momentum uses the shortest possible time, so the chain may last longer. Your next kill must qualify for an EXP chain. The timer starts when the reward arrives, so a connection delay can affect it slightly.';
            else
                title = 'Estimated EXP chain timer ended';
                help = 'The estimated timer has ended, but the EXP chain may still be active. When the defeated monster\'s level is unknown, Momentum uses the shortest possible time. Another EXP chain reward starts a new timer.';
            end
        else
            help = 'Momentum is waiting for an EXP chain reward. It then starts an estimated timer using Phoenix EXP chain rules.';
        end
    elseif id == 'no_exp' then
        if view.no_exp_reason == 'distance' then help = 'Phoenix reported that you were too far from the defeated monster to receive EXP.';
        elseif view.no_exp_reason == 'sync_target' then help = 'Phoenix reported that your Level Sync target was unavailable for this EXP reward. The target may have been KO\'d or too far from the defeated monster.';
        else help = 'Phoenix has not sent a recent reason for missing EXP. A missing reward alone cannot tell Momentum what happened.'; end
    elseif id == 'food' then
        help = definition.help;
        if view.food and not view.food_name then help = help .. ' Your food effect is active, but Momentum did not see which food you used.'; end
        if view.food and not view.food_seconds then help = help .. ' The game has not provided the time left for this food effect.'; end
    elseif id == 'goal' and view.goal then
        help = (view.goal.label or 'Current goal') .. '. ' .. (view.goal.reason or definition.help);
    elseif id == 'elapsed' then
        help = 'This counts time while the session is running. Pauses and time while Momentum was unloaded do not count. You can continue a saved session after reloading.';
    elseif id == 'status' and view.collecting then
        help = 'EXP/HR and LP/HR appear after 60 seconds of session time. Paused time does not count.';
    end
    return title, value, help;
end

local function draw_tooltip(settings, view, id, context, info)
    if not id then hover_id, hover_since = nil, nil; return; end
    local now = context.now or os.clock();
    if id ~= hover_id then
        hover_id, hover_since, hover_updated = id, now, nil;
    end
    if now - hover_since < 0.25 then return; end
    if not hover_updated or now - hover_updated >= 0.2 then
        hover_title, hover_value, hover_help = tooltip(settings, view, id, info);
        hover_updated = now;
    end
    if not hover_title then return; end
    local colors = settings.style.window_colors;
    imgui.PushStyleColor(ImGuiCol_PopupBg, colors.card);
    imgui.PushStyleColor(ImGuiCol_Text, colors.text);
    imgui.PushStyleColor(ImGuiCol_Border, colors.border);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 12, 10 });
    imgui.PushStyleVar(ImGuiStyleVar_PopupRounding, 5);
    local pushed = fonts.push_window(settings.style, settings.window.font_size);
    if imgui.BeginTooltip() then
        imgui.PushTextWrapPos(math.max(120, math.min(440, imgui.GetIO().DisplaySize.x - 32)));
        imgui.TextColored(colors.heading, hover_title);
        imgui.TextUnformatted(hover_value);
        imgui.Separator();
        imgui.TextUnformatted(hover_help);
        if context.preview then imgui.TextColored(colors.muted, 'Sample preview'); end
        imgui.PopTextWrapPos();
        imgui.EndTooltip();
    end
    fonts.pop(pushed);
    imgui.PopStyleVar(2);
    imgui.PopStyleColor(3);
end

function hud.draw_inline(settings, view, width, height, context)
    context = context or {};
    local sample_width = context.preview and tonumber(context.width);
    if context.chat == nil and not context.chat_checked then
        local previous = last_context[settings] or {};
        context = { chat = previous.chat, chat_visible = previous.chat_visible, chat_checked = previous.chat_checked,
            chat_windows = previous.chat_windows, now = context.now or previous.now, preview = context.preview,
            report_font = context.report_font };
    end
    local actual = hud.bounds(settings, view, context);
    local simulated_width = false;
    if sample_width and sample_width > 0 and sample_width < math.huge then
        actual = { width = math.min(sample_width, imgui.GetIO().DisplaySize.x), height = actual.height or settings.bar.height };
        simulated_width = true;
    end
    local x, y = imgui.GetCursorScreenPos();
    local shown_width = math.max(1, math.min(width, actual.width or settings.bar.width));
    height = height or actual.height or settings.bar.height;
    local info;
    if actual.hidden then
        info = { overflow = false, hidden_count = 0, hidden_readouts = {}, unavailable = true, reason = actual.reason };
        imgui.GetWindowDrawList():AddRectFilled({ x, y }, { x + shown_width, y + height }, theme.u32(settings.style.colors.background, settings.style.opacity), math.min(settings.style.rounding, height / 2));
    else
        local rect = { x = x, y = y, width = actual.width, height = height };
        local list = imgui.GetWindowDrawList();
        clip_pixels(list, x, y, x + shown_width, y + height);
        local ignored, hovered;
        ignored, hovered, info = paint(settings, view, rect, context.preview, nil, nil, context.report_font);
        list:PopClipRect();
    end
    info.bar_width, info.preview_width = actual.width, shown_width;
    info.preview_clipped = actual.width ~= nil and shown_width < actual.width;
    info.simulated_width = simulated_width;
    imgui.Dummy({ shown_width, height });
    return info;
end

local function controls(settings, rect, width, height, chat)
    imgui.SetCursorScreenPos({ rect.x, rect.y });
    imgui.InvisibleButton('##momentum_drag', { rect.width, rect.height });
    local mx, my = imgui.GetMousePos();
    local edge_x = mx >= rect.x + rect.width - 7;
    local top_edge = rect.anchor == 'top';
    local edge_y = top_edge and my < rect.y + 6 or not top_edge and my >= rect.y + rect.height - 6;
    if imgui.IsItemActivated() then
        gesture = { x = mx, y = my, rect = rect, width = edge_x, height = edge_y, docked = settings.bar.docked, dirty = false,
            auto_width = settings.bar.auto_width, top_edge = top_edge, anchor = rect.anchor,
            saved_width = settings.bar.width, screen_width = width, screen_height = height };
    end
    if gesture and imgui.IsItemActive() then
        local dx, dy = mx - gesture.x, my - gesture.y;
        if gesture.dirty or dx ~= 0 or dy ~= 0 then
            if settings.bar.docked and not gesture.rect.anchor then layout.detach(settings.bar, gesture.rect); end
            if gesture.width or gesture.height then
                local next_width = gesture.width and gesture.rect.width + dx or gesture.rect.width;
                local next_height = gesture.height and gesture.rect.height + dy * (gesture.top_edge and -1 or 1) or gesture.rect.height;
                if gesture.width then
                    if settings.bar.docked then layout.detach(settings.bar, gesture.rect); end
                    settings.bar.auto_width = false;
                end
                layout.resize(settings.bar, next_width, next_height, width, height);
                if gesture.height and gesture.top_edge and not settings.bar.docked then
                    settings.bar.y = layout.clamp(gesture.rect.y + gesture.rect.height - settings.bar.height, 0, height - settings.bar.height);
                end
                if not gesture.width then
                    settings.bar.auto_width, settings.bar.width = gesture.auto_width, gesture.saved_width;
                end
            else
                if settings.bar.docked then layout.detach(settings.bar, gesture.rect); end
                layout.move(settings.bar, gesture.rect.x + dx, gesture.rect.y + dy, width, height, false, gesture.rect.width, chat);
            end
            gesture.anchor = settings.bar.docked and rect.anchor or nil;
            gesture.dirty = true;
        end
    end
    if imgui.IsItemHovered() or imgui.IsItemActive() then
        local resize_x, resize_y, resize_top = edge_x, edge_y, top_edge;
        if gesture then resize_x, resize_y, resize_top = gesture.width, gesture.height, gesture.top_edge; end
        local diagonal = resize_top and ImGuiMouseCursor_ResizeNESW or ImGuiMouseCursor_ResizeNWSE;
        local cursor = resize_x and resize_y and diagonal or resize_x and ImGuiMouseCursor_ResizeEW
            or resize_y and ImGuiMouseCursor_ResizeNS or ImGuiMouseCursor_ResizeAll;
        if cursor then imgui.SetMouseCursor(cursor); end
        imgui.GetWindowDrawList():AddRect({ rect.x, rect.y }, { rect.x + rect.width, rect.y + rect.height }, theme.u32(settings.style.colors.chain), settings.style.rounding, 0, 1);
    end
end

function hud.cancel_layout_gesture()
    gesture = nil;
    hover_id, hover_since = nil, nil;
end

function hud.draw(settings, view, context)
    context = context or {};
    last_context[settings] = { chat = context.chat, chat_visible = context.chat_visible, chat_checked = context.chat_checked,
        chat_windows = context.chat_windows, now = context.now, preview = context.preview };
    local display = imgui.GetIO().DisplaySize;
    local width, height = display.x, display.y;
    if width <= 0 or height <= 0 then return false; end
    local changed = false;
    local movable = context.shift and not context.typing and not settings.bar.locked;
    local mouse_down = imgui.IsMouseDown(ImGuiMouseButton_Left);
    if gesture and (not mouse_down or not movable or width ~= gesture.screen_width or height ~= gesture.screen_height) then
        if not mouse_down and gesture.dirty and not gesture.width and not gesture.height then
            layout.move(settings.bar, settings.bar.x, settings.bar.y, width, height, true, gesture.rect.width, context.chat);
        end
        changed = gesture.dirty;
        gesture = nil;
    end
    local rect = hud.bounds(settings, view, context);
    if gesture and (rect.hidden or rect.anchor ~= gesture.anchor) then
        changed = gesture.dirty or changed;
        gesture = nil;
    end
    if rect.hidden then hover_id, hover_since = nil, nil; return changed; end
    local mx, my = imgui.GetMousePos();
    local hovering = settings.display.hover and not context.shift and not context.typing and not gesture and inside(rect, mx, my)
        and not imgui.IsAnyMouseDown() and not imgui.IsWindowHovered(hover_flags);
    local hovered, info;
    local flags = bit.bor(ImGuiWindowFlags_NoTitleBar, ImGuiWindowFlags_NoResize, ImGuiWindowFlags_NoMove, ImGuiWindowFlags_NoCollapse,
        ImGuiWindowFlags_NoScrollbar, ImGuiWindowFlags_NoScrollWithMouse, ImGuiWindowFlags_NoSavedSettings, ImGuiWindowFlags_NoBackground,
        ImGuiWindowFlags_NoFocusOnAppearing, ImGuiWindowFlags_NoNav);
    if not movable then flags = bit.bor(flags, ImGuiWindowFlags_NoInputs); end
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 0, 0 });
    imgui.PushStyleVar(ImGuiStyleVar_WindowMinSize, { 1, 1 });
    imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0);
    imgui.SetNextWindowPos({ rect.x, rect.y }, ImGuiCond_Always);
    imgui.SetNextWindowSize({ rect.width, rect.height }, ImGuiCond_Always);
    if imgui.Begin('##momentum_bar', true, flags) then
        local overflow;
        overflow, hovered, info = paint(settings, view, rect, context.preview, hovering and mx or nil, my);
        last_render[settings] = info;
        local drawn = last_drawn[settings.bar] or {};
        drawn.x, drawn.y, drawn.width, drawn.height = rect.x, rect.y, rect.width, rect.height;
        drawn.height_setting = settings.bar.height;
        last_drawn[settings.bar] = drawn;
        if movable then controls(settings, rect, width, height, context.chat); end
    end
    imgui.End();
    imgui.PopStyleVar(3);
    draw_tooltip(settings, view, hovered, context, info);
    return changed;
end

if MOMENTUM_TEST_MODE then hud._tooltip = tooltip; end

return hud;
