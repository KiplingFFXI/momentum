local bitmap = {};
local assets = require('ui.client_assets');
local theme = require('ui.theme');
local kinds = { ['Original FFXI'] = 'original', ['XI View'] = 'xiview' };
local names = { original = 'Original FFXI', xiview = 'XI View' };
local held = {};
local p1, p2, uv1, uv2 = { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 };

local function finite(value)
    return type(value) == 'number' and value == value and value ~= math.huge and value ~= -math.huge;
end

local function pixel(value) return math.floor(value + 0.5); end

local function rgb565(value)
    return { math.floor(value / 2048) * 255 / 31, math.floor(value / 32) % 64 * 255 / 63, value % 32 * 255 / 31 };
end

local function texel(raw, blocks, x, y)
    local block = math.floor(y / 4) * (raw.width / 4) + math.floor(x / 4);
    local index = y % 4 * 4 + x % 4;
    local byte = raw.dds:byte(129 + block * 16 + math.floor(index / 2));
    local alpha = index % 2 == 0 and byte % 16 or math.floor(byte / 16);
    if alpha == 0 then return 0, 0; end
    local colors = blocks[block];
    if not colors then
        local a, b, c, d = raw.dds:byte(137 + block * 16, 140 + block * 16);
        colors = { rgb565(a + b * 256), rgb565(c + d * 256), {}, {} };
        for channel = 1, 3 do
            colors[3][channel] = (2 * colors[1][channel] + colors[2][channel]) / 3;
            colors[4][channel] = (colors[1][channel] + 2 * colors[2][channel]) / 3;
        end
        blocks[block] = colors;
    end
    local indices = raw.dds:byte(141 + block * 16 + math.floor(index / 4));
    local color = colors[math.floor(indices / 4 ^ (index % 4)) % 4 + 1];
    return alpha, math.max(color[1], color[2], color[3]);
end

-- Only printable English cells are retained. The full source and temporary decoded blocks stay in preparation.
local function parse(raw, image, kind)
    if type(raw) ~= 'table' or type(raw.dds) ~= 'string' or raw.format ~= 'DXT3'
        or raw.width ~= 1024 or raw.height ~= 64 or raw.dds:sub(1, 4) ~= 'DDS '
        or raw.dds:sub(85, 88) ~= 'DXT3' or #raw.dds ~= 128 + raw.width * raw.height then return nil; end
    if type(image) ~= 'table' or not finite(image.id) or image.id <= 0
        or image.width ~= raw.width or image.height ~= raw.height then return nil; end
    local face = { kind = kind, name = names[kind], image = image, glyphs = {}, size = 16,
        ink_top = 16, ink_bottom = 0, has_shadow = false };
    local blocks = {};
    for code = 32, 126 do
        local index, right = code - 32, -1;
        local u, v = index % 64 * 16, math.floor(index / 64) * 16;
        local tops, bottoms, shadows = {}, {}, {};
        for y = 0, 15 do
            for x = 0, 15 do
                local alpha, bright = texel(raw, blocks, u + x, v + y);
                if alpha > 0 then
                    tops[x], bottoms[x] = math.min(tops[x] or y, y), y + 1;
                    if bright < 128 then shadows[x] = true; end
                    -- Dark pixels can belong to the next cell's shadow, so they cannot widen the advance.
                    if alpha >= 8 and bright >= 128 then right = math.max(right, x); end
                end
            end
        end
        if code ~= 32 and right < 0 then return nil; end
        local width = code == 32 and 8 or math.min(16, right + 2);
        local top, bottom = 16, 0;
        if code ~= 32 then
            for x = 0, width - 1 do
                if tops[x] then top, bottom = math.min(top, tops[x]), math.max(bottom, bottoms[x]); end
                if shadows[x] then face.has_shadow = true; end
            end
            face.ink_top, face.ink_bottom = math.min(face.ink_top, top), math.max(face.ink_bottom, bottom);
        end
        face.glyphs[code] = { advance = width, ink_top = top, ink_bottom = bottom,
            u1 = u / image.width, v1 = v / image.height, u2 = (u + width) / image.width, v2 = (v + 16) / image.height };
    end
    return face;
end

local function current(kind)
    local saved = held[kind];
    if saved and saved.face and assets.texture(kind, 'moji') == saved.image then return saved.face; end
end

local function prepare_kind(kind)
    assets.prepare_font(kind);
    local image = assets.texture(kind, 'moji');
    local saved = held[kind];
    if not image then held[kind] = nil; return nil; end
    if not saved or saved.image ~= image then
        local raw = assets.font_pixels(kind);
        saved = { image = image, face = parse(raw, image, kind) };
        held[kind] = saved;
    end
    return saved.face;
end

-- File reads, uploads and metric parsing happen only here, between frames.
function bitmap.prepare(name)
    local kind = kinds[name];
    if not kind then return nil; end
    local face = prepare_kind(kind);
    if not face and kind == 'xiview' then return prepare_kind('original'); end
    return face;
end

-- This lookup never reads pixels or prepares a missing texture, including after device replacement.
function bitmap.face(name)
    local kind = kinds[name];
    if not kind then return nil; end
    return current(kind) or (kind == 'xiview' and current('original')) or nil;
end

-- Consume complete UTF-8 characters. Unsupported characters have one visible question mark; NBSP uses a space.
local function next_character(text, at)
    local first = text:byte(at);
    if first < 128 then return first, at + 1; end
    local length = first >= 194 and first <= 223 and 2 or first >= 224 and first <= 239 and 3
        or first >= 240 and first <= 244 and 4 or 1;
    if length == 1 then return 63, at + 1; end
    local second = text:byte(at + 1);
    if not second or second < 128 or second > 191 or first == 224 and second < 160
        or first == 237 and second > 159 or first == 240 and second < 144 or first == 244 and second > 143 then
        return 63, at + 1;
    end
    for offset = 2, length - 1 do
        local byte = text:byte(at + offset);
        if not byte or byte < 128 or byte > 191 then return 63, at + 1; end
    end
    return first == 194 and second == 160 and 32 or 63, at + length;
end

local function walk(face, text, size, list, origin_x, origin_y, color)
    size = finite(size) and math.max(1, pixel(size)) or face.size;
    local factor, x, y, widest, at = size / face.size, 0, 0, 0, 1;
    while at <= #text do
        local code;
        code, at = next_character(text, at);
        if code == 10 then
            widest, x, y = math.max(widest, x), 0, y + size;
        elseif code == 13 and text:byte(at) == 10 then
            -- The following newline advances the line once.
        else
            local glyph = face.glyphs[code == 9 and 32 or code] or face.glyphs[63];
            local width = math.max(1, pixel(glyph.advance * factor));
            if list and code ~= 32 and code ~= 9 then
                p1[1], p1[2], p2[1], p2[2] = origin_x + x, origin_y + y, origin_x + x + width, origin_y + y + size;
                uv1[1], uv1[2], uv2[1], uv2[2] = glyph.u1, glyph.v1, glyph.u2, glyph.v2;
                list:AddImage(face.image.id, p1, p2, uv1, uv2, color);
            end
            x = x + width * (code == 9 and 4 or 1);
        end
    end
    return math.max(widest, x), #text > 0 and y + size or 0;
end

function bitmap.measure(face, text, size)
    if not face or current(face.kind) ~= face then return nil; end
    return walk(face, tostring(text or ''), size);
end

function bitmap.draw(list, face, text, x, y, size, color, shadow)
    if not face or current(face.kind) ~= face or not finite(x) or not finite(y) then return nil; end
    text, x, y = tostring(text or ''), pixel(x), pixel(y);
    -- The normal client artwork already includes its soft edge and dark shadow. Do not double that shadow.
    if shadow and not face.has_shadow then
        walk(face, text, size, list, x + 1, y + 1, theme.u32({ 0, 0, 0, color[4] * 220 / 255 }));
    end
    return walk(face, text, size, list, x, y, theme.u32(color));
end

return bitmap;
