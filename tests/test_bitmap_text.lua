local original_assets = package.loaded['ui.client_assets'];
local bitmap_module = package.loaded['ui.bitmap_text'];
local count = 0;
local function check(value, message) count = count + 1; assert(value, message); end
local function equal(actual, expected, message)
    check(actual == expected, message .. ': ' .. tostring(actual) .. ' ~= ' .. tostring(expected));
end

local function make_raw(shadow)
    local blocks = {};
    for block_y = 0, 7 do
        for block_x = 0, 255 do
            local alpha, indices = {}, {};
            for row = 0, 3 do
                local opacity, selectors = 0, 0;
                for column = 0, 3 do
                    local px, py = block_x * 4 + column, block_y * 4 + row;
                    local code = 32 + math.floor(py / 16) * 64 + math.floor(px / 16);
                    local x, y, width = px % 16, py % 16, code % 5 + 4;
                    local bright = code > 32 and code <= 126 and x >= 1 and x <= width - 2 and y >= 3 and y <= 10;
                    local dark = shadow and code > 32 and code <= 126 and x < width and y >= 2 and y <= 11;
                    if bright or dark then opacity = opacity + (bright and 15 or 7) * 16 ^ column; end
                    if not bright then selectors = selectors + 4 ^ column; end
                end
                alpha[#alpha + 1] = string.char(opacity % 256, math.floor(opacity / 256));
                indices[#indices + 1] = string.char(selectors);
            end
            blocks[#blocks + 1] = table.concat(alpha) .. '\255\255\0\0' .. table.concat(indices);
        end
    end
    return { width = 1024, height = 64, format = 'DXT3',
        dds = 'DDS ' .. string.rep('\0', 80) .. 'DXT3' .. string.rep('\0', 40)
            .. table.concat(blocks) .. string.rep('\0', 1024 * (64 - 32)) };
end

local raw = make_raw(true);
local textures, source, prepare_calls, pixel_reads, generation = {}, { original = raw, xiview = raw }, 0, 0, 0;
local available = { original = true, xiview = false };
local next_id = 1;
package.loaded['ui.client_assets'] = {
    prepare_font = function(kind)
        prepare_calls = prepare_calls + 1;
        if available[kind] and not textures[kind] then
            textures[kind] = { id = next_id, width = 1024, height = 64 };
            next_id, generation = next_id + 1, generation + 1;
        end
        return textures[kind] ~= nil;
    end,
    texture = function(kind, name) equal(name, 'moji', 'Only the font atlas is queried'); return textures[kind]; end,
    font_pixels = function(kind) pixel_reads = pixel_reads + 1; return source[kind]; end,
    generation = function() return generation; end,
};
package.loaded['ui.bitmap_text'] = nil;
local bitmap = require('ui.bitmap_text');
equal(bitmap.face('Original FFXI'), nil, 'Cold native lookup does not prepare');
equal(bitmap.face('Arial'), nil, 'Ordinary fonts have no bitmap face');
equal(bitmap.prepare('Arial'), nil, 'Ordinary fonts need no bitmap preparation');
equal(prepare_calls, 0, 'No preparation is hidden in lookup');
equal(pixel_reads, 0, 'No pixels are read by lookup');
local face = assert(bitmap.prepare('Original FFXI'));
equal(face.name, 'Original FFXI', 'The prepared face reports its actual artwork name');
equal(face.ink_top, 2, 'Ink bounds include translucent shadow above the bright glyph');
equal(face.ink_bottom, 12, 'Ink bounds include translucent shadow below the bright glyph');
check(face.has_shadow, 'Embedded dark edge is detected');
equal(face.glyphs[65].advance, 4, 'Dark edge does not enlarge the bright glyph advance');
equal(face.glyphs[66].advance, 5, 'Glyph advances stay proportional');
equal(face.glyphs[32].advance, 8, 'Space retains the native eight-pixel advance');
equal(face.glyphs[96].v1, 0.25, 'Second row uses the uploaded crop height');
equal(face.glyphs[96].v2, 0.5, 'The cropped atlas contains the complete second row');
local glyphs = 0;
for _, glyph in pairs(face.glyphs) do
    glyphs = glyphs + 1;
    check(glyph.pixels == nil and glyph.dds == nil, 'Glyphs retain metrics and UVs, not decoded pixel rows');
end
equal(glyphs, 95, 'Only printable ASCII is retained');
check(face.raw == nil and face.dds == nil, 'Full source is not retained by the bitmap face');
equal(bitmap.prepare('Original FFXI'), face, 'Warm preparation keeps the same descriptor');
equal(pixel_reads, 1, 'Warm preparation does not reparse source pixels');
equal(bitmap.prepare('XI View'), face, 'Unavailable XI View falls back to Original');
equal(bitmap.face('XI View'), face, 'Fallback lookup is cached');
available.xiview = true;
local overlay = assert(bitmap.prepare('XI View'));
equal(overlay.name, 'XI View', 'The overlay face reports its actual artwork name');
check(overlay ~= face, 'Overlay has its own descriptor');
equal(bitmap.face('Original FFXI'), face, 'Cached overlay cannot replace explicitly selected stock');
equal(bitmap.face('XI View'), overlay, 'Selected overlay is used when available');

local draws = {};
local list = { AddImage = function(_, id, a, b, uv_a, uv_b, tint)
    draws[#draws + 1] = { id = id, x = a[1], y = a[2], right = b[1], bottom = b[2],
        u1 = uv_a[1], v1 = uv_a[2], u2 = uv_b[1], v2 = uv_b[2], tint = tint };
end };
local color = { 0.2, 0.4, 0.6, 0.5 };
local expected_tint = require('ui.theme').u32(color);
local calls_before, reads_before = prepare_calls, pixel_reads;
for _, size in ipairs({ 1, 8, 12, 13, 14, 15, 16, 17, 24, 32 }) do
    draws = {};
    local width, height = bitmap.measure(face, 'ABC', size);
    local drawn, drawn_height = bitmap.draw(list, face, 'ABC', -0.4, 2.5, size, color, true);
    equal(drawn, width, 'Draw and measurement widths agree at every size');
    equal(drawn_height, height, 'Draw and measurement heights agree');
    equal(#draws, 3, 'Native shadow does not gain a duplicate shadow pass');
    equal(draws[1].x, 0, 'Fractional starting x snaps to a pixel');
    equal(draws[1].y, 3, 'Half-pixel starting y snaps to a pixel');
    equal(draws[3].right, width, 'Last glyph reaches exactly the measured width');
    for _, draw in ipairs(draws) do
        check(draw.right > draw.x and draw.bottom > draw.y, 'Every glyph has positive geometry');
        equal(draw.tint, expected_tint, 'Configured RGB and alpha tint reach the native texture');
        check(draw.u1 >= 0 and draw.v1 >= 0 and draw.u2 <= 1 and draw.v2 <= 1, 'UVs stay within the cropped atlas');
        equal(draw.x, math.floor(draw.x), 'Glyph origins are integral');
        equal(draw.right, math.floor(draw.right), 'Glyph ends are integral');
    end
end
equal(bitmap.measure(face, 'A B', 16), 17, 'Space advance is included');
equal(bitmap.measure(face, 'A\tB', 16), 41, 'Tab uses four native spaces');
local width, height = bitmap.measure(face, 'A\r\nBB', 16);
equal(width, 10, 'CRLF measures the widest line once');
equal(height, 32, 'CRLF advances only one line');
equal(bitmap.measure(face, '\195\169', 16), face.glyphs[63].advance, 'Unsupported valid UTF-8 consumes one character');
equal(bitmap.measure(face, '\194\160', 16), 8, 'Nonbreaking space uses the space advance');
equal(bitmap.measure(face, '\192\128', 16), face.glyphs[63].advance * 2, 'Invalid UTF-8 bytes each use a fallback');
equal(bitmap.measure(face, '', 16), 0, 'Empty text has zero width');
equal(bitmap.draw(list, face, '', 0, 0, 16, color), 0, 'Empty drawing has zero width');
equal(bitmap.draw(list, face, 'A', 0/0, 0, 16, color), nil, 'Invalid coordinates cannot reach the renderer');
equal(prepare_calls, calls_before, 'Drawing and measurement do not prepare resources');
equal(pixel_reads, reads_before, 'Drawing and measurement do not read pixels');

textures.original, generation = nil, generation + 1;
equal(bitmap.face('Original FFXI'), nil, 'Device loss makes an old face unavailable');
equal(bitmap.measure(face, 'A', 16), nil, 'A stale descriptor cannot be measured for a draw');
equal(bitmap.draw(list, face, 'A', 0, 0, 16, color), nil, 'A released texture is never drawn');
local replacement = assert(bitmap.prepare('Original FFXI'));
check(replacement ~= face, 'New texture identity creates fresh metrics');
equal(bitmap.face('XI View'), overlay, 'Another kind changing leaves the overlay descriptor stable');

textures.original = nil;
source.original = make_raw(false);
local unshadowed = assert(bitmap.prepare('Original FFXI'));
check(not unshadowed.has_shadow, 'A source without dark pixels is identified');
draws = {};
bitmap.draw(list, unshadowed, 'A', 0, 0, 16, color, true);
equal(#draws, 2, 'An optional shadow is added only when the source has none');
equal(draws[1].x, 1, 'Optional shadow is offset one pixel');
equal(draws[1].tint, require('ui.theme').u32({ 0, 0, 0, color[4] * 220 / 255 }), 'Optional shadow preserves configured transparency');
equal(draws[2].tint, expected_tint, 'Foreground tint is unchanged by the shadow');
draws = {};
bitmap.draw(list, unshadowed, 'A', 0, 0, 16, color, false);
equal(#draws, 1, 'Turning the optional shadow off leaves one pass');

textures.original = nil;
source.original = { format = 'DXT3', width = 1024, height = 2048, dds = raw.dds:sub(1, -2) };
equal(bitmap.prepare('Original FFXI'), nil, 'Truncated source pixels fail closed');
equal(bitmap.face('Original FFXI'), nil, 'Cached overlay is not a stock fallback');
local failed_reads = pixel_reads;
equal(bitmap.prepare('Original FFXI'), nil, 'Unsupported uploaded source remains unavailable');
equal(pixel_reads, failed_reads, 'Unsupported source is not reparsed every frame');

package.loaded['ui.client_assets'] = original_assets;
package.loaded['ui.bitmap_text'] = bitmap_module;
return { count = count };
