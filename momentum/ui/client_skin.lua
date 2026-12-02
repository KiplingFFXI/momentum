local assets = require('ui.client_assets');
local bit = require('bit');
local theme = require('ui.theme');
local skin = {};

local first, last, uv_first, uv_last = { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 };
local native_background = { 49 / 255, 48 / 255, 90 / 255 };
local background_tint = { 1, 1, 1, 1 };

local function finite(value)
    return type(value) == 'number' and value == value and value > -math.huge and value < math.huge;
end

local function valid(rect)
    return type(rect) == 'table' and finite(rect.x) and finite(rect.y) and finite(rect.width)
        and finite(rect.height) and rect.width > 0 and rect.height > 0;
end

local function texture(kind, name, size)
    local value = assets.texture(kind, name);
    if value and value.id and value.width == size and value.height == size then return value; end
end

-- The binding copies these vectors before the next piece changes them.
local function image(list, art, x, y, width, height, u, v, source_width, source_height, tint, radius, corners)
    if width <= 0 or height <= 0 then return; end
    first[1], first[2], last[1], last[2] = x, y, x + width, y + height;
    uv_first[1], uv_first[2] = u / art.width, v / art.height;
    uv_last[1], uv_last[2] = (u + source_width) / art.width, (v + source_height) / art.height;
    if radius and radius >= 1 and corners ~= 0 then
        list:AddImageRounded(art.id, first, last, uv_first, uv_last, tint, radius, corners);
    else
        list:AddImage(art.id, first, last, uv_first, uv_last, tint);
    end
end

local function rectangle(list, x, y, width, height, tint)
    if width <= 0 or height <= 0 then return; end
    first[1], first[2], last[1], last[2] = x, y, x + width, y + height;
    list:AddRectFilled(first, last, tint, math.min(1, width / 2, height / 2));
end

local function edge(list, art, even, x, y, width, height, u, v, source_width, source_height, scale, tint)
    if even then
        image(list, art, x, y, width, height, u, v, source_width, source_height, tint);
        return;
    end
    local step_x, step_y = source_width * scale, source_height * scale;
    for top = 0, height - 0.001, step_y do
        for left = 0, width - 0.001, step_x do
            local part_width, part_height = math.min(step_x, width - left), math.min(step_y, height - top);
            image(list, art, x + left, y + top, part_width, part_height, u, v,
                part_width / scale, part_height / scale, tint);
        end
    end
end

local function tile_span(index, count, final_start, size)
    if index == count then return final_start, size; end
    return (index - 1) * 128, index == count - 1 and final_start or index * 128;
end

local function tiles(size, radius)
    local count = math.ceil(size / 128);
    local final_start = (count - 1) * 128;
    if count > 1 and radius >= 1 then
        -- Leave a full corner on a narrow final tile. Interior tiles always have square edges.
        final_start = math.min(final_start, size - math.ceil(radius + 1));
    end
    return count, final_start;
end

local function radius(settings, rect)
    return math.min(settings.style.rounding, rect.width / 2, rect.height / 2);
end

function skin.background(list, settings, rect)
    if not valid(rect) then return false; end
    local art = texture('frame', 'newtex', 128);
    if not art then return false; end
    local color = settings.style.colors.background;
    local native = true;
    for index = 1, 3 do
        if math.abs(color[index] - native_background[index]) > 0.002 then native = false; break; end
    end
    for index = 1, 3 do background_tint[index] = native and 1 or color[index]; end
    background_tint[4] = color[4];
    local tint = theme.u32(background_tint, settings.style.opacity);
    local rounding = radius(settings, rect);
    local columns, final_left = tiles(rect.width, rounding);
    local rows, final_top = tiles(rect.height, rounding);
    for row = 1, rows do
        local top, bottom = tile_span(row, rows, final_top, rect.height);
        for column = 1, columns do
            local left, right = tile_span(column, columns, final_left, rect.width);
            local corners = 0;
            if rounding >= 1 then
                if row == 1 and column == 1 then corners = bit.bor(corners, ImDrawFlags_RoundCornersTopLeft); end
                if row == 1 and column == columns then corners = bit.bor(corners, ImDrawFlags_RoundCornersTopRight); end
                if row == rows and column == 1 then corners = bit.bor(corners, ImDrawFlags_RoundCornersBottomLeft); end
                if row == rows and column == columns then corners = bit.bor(corners, ImDrawFlags_RoundCornersBottomRight); end
            end
            local width, height = right - left, bottom - top;
            image(list, art, rect.x + left, rect.y + top, width, height, 0, 0, width, height, tint, rounding, corners);
        end
    end
    return true;
end

function skin.border(list, settings, rect)
    if not valid(rect) or not settings.style.border then return false; end
    -- The game's corner sprites are square. Let the HUD draw a matching outline around a rounded background.
    if radius(settings, rect) >= 1 then return false; end
    local corner = texture('frame', 'corner', 32);
    local horizontal, vertical = texture('frame', 'hfr1', 32), texture('frame', 'vfr1', 32);
    if not corner or not horizontal or not vertical then return false; end
    local x, y, width, height = rect.x, rect.y, rect.width, rect.height;
    local extent = math.min(4, width / 2, height / 3);
    local tint = theme.u32(settings.style.colors.border);
    image(list, corner, x, y, extent, extent, 0, 0, 16, 16, tint);
    image(list, corner, x + width - extent, y, extent, extent, 16, 0, 16, 16, tint);
    image(list, corner, x, y + height - extent, extent, extent, 0, 16, 16, 16, tint);
    image(list, corner, x + width - extent, y + height - extent, extent, extent, 16, 16, 16, 16, tint);
    edge(list, horizontal, horizontal.across, x + extent, y, width - extent * 2, extent, 0, 0, 32, 16, extent / 16, tint);
    edge(list, horizontal, horizontal.across, x + extent, y + height - extent, width - extent * 2, extent, 0, 16, 32, 16, extent / 16, tint);
    edge(list, vertical, vertical.down, x, y + extent, extent, height - extent * 2, 0, 0, 16, 32, extent / 16, tint);
    edge(list, vertical, vertical.down, x + width - extent, y + extent, extent, height - extent * 2, 16, 0, 16, 32, extent / 16, tint);
    return true;
end

-- Full background fills stay in the ordinary HUD painter.
function skin.rail(list, rect, fraction, fill_color, track_color, direction, kind)
    if not valid(rect) then return false; end
    fraction = finite(fraction) and math.max(0, math.min(1, fraction)) or 0;
    local art = (kind == 'xiview' and texture('xiview', 'gauge', 64)) or texture('original', 'gauge', 64);
    local x, y, width, height = rect.x, rect.y, rect.width, rect.height;
    local track, fill = theme.u32(track_color, 0.55), theme.u32(fill_color);
    if not art then
        rectangle(list, x, y, width, height, track);
        local left = direction == 'left' and x + width * (1 - fraction) or x;
        rectangle(list, left, y, width * fraction, height, fill);
        return true;
    end
    local cap = math.min(height / 2, width / 2);
    local body = width - cap * 2;
    image(list, art, x, y, cap, height, 0, 8, 4, 8, track);
    image(list, art, x + cap, y, body, height, 0, 0, 64, 8, track);
    image(list, art, x + width - cap, y, cap, height, 4, 8, 4, 8, track);
    if fraction > 0 and body > 0 then
        local inset = height / 8;
        local left = x + cap + (direction == 'left' and body * (1 - fraction) or 0);
        image(list, art, left, y + inset, body * fraction, height - inset * 2, 0, 0, 64, 8, fill);
    end
    return true;
end

function skin.reason(settings)
    local kind = theme.gauge_art(settings.style.preset);
    if not kind then return nil; end
    local frame;
    local border = settings.style.border and settings.style.rounding < 1;
    if not texture('frame', 'newtex', 128) or border and (not texture('frame', 'corner', 32)
        or not texture('frame', 'hfr1', 32) or not texture('frame', 'vfr1', 32)) then
        frame = 'Some client window artwork is unavailable. Missing pieces use the regular bar.';
    end
    local gauge;
    local rail = settings.display.show_fill and settings.style.fill_style == 'rail';
    if rail and not texture(kind, 'gauge', 64) then
        if kind == 'xiview' and texture('original', 'gauge', 64) then
            gauge = 'XI View gauge artwork is unavailable. Using the stock gauge.';
        else
            gauge = 'Client gauge artwork is unavailable. Using the regular progress line.';
        end
    end
    if frame and gauge then return frame .. ' ' .. gauge; end
    return frame or gauge;
end

return skin;
