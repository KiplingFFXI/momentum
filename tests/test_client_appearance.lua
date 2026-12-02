local defaults = require('ui.defaults');
local profiles = require('ui.profiles');
local theme = require('ui.theme');
local imgui = require('imgui');
local count = 0;
local function check(condition, message)
    count = count + 1;
    assert(condition, message);
end

local base = defaults.make();
base.style.font, base.style.window_font = 'Ashita', 'XI View';
theme.apply(base, 'XI View');
check(base.style.font == 'Ashita' and base.style.window_font == 'XI View', 'Skin choice preserves both font choices');
local profile = profiles.capture(base);
local loaded = defaults.make();
profiles.apply(loaded, profile);
loaded = defaults.tidy(loaded);
check(loaded.style.preset == 'XI View' and loaded.style.window_font == 'XI View', 'Profiles restore the new skin and settings font');
local old = defaults.make();
old.style.font, old.style.window_font = 'Tahoma', nil;
old.style.preset, old.style.palette_version = 'Classic FFXI', 1;
old.style.colors.background = { 19 / 255, 39 / 255, 90 / 255, 1 };
profiles.apply(loaded, old);
loaded = defaults.tidy(loaded);
check(loaded.style.window_font == 'Match bar' and loaded.style.font == 'Tahoma', 'Old profiles follow their saved bar font');
check(loaded.style.colors.background[1] == 19 / 255, 'An existing Classic palette stays in place');
theme.apply(loaded, 'Classic FFXI');
check(loaded.style.colors.background[1] == 16 / 255, 'Choosing Classic explicitly sets the new palette');

local atlas = { Locked = true, Fonts = {} };
local ashita_face, emitted, sizes, reads = {}, {}, {}, {};
local use_overlay = false;
local original_get_io = imgui.GetIO;
imgui.GetIO = function()
    local result = original_get_io();
    result.Fonts, result.FontDefault = atlas, ashita_face;
    return result;
end
package.loaded['ui.client_fonts'] = { path = function(name)
    reads[name] = (reads[name] or 0) + 1;
    if name == 'Original FFXI' then return 'cache/momentum-original-v1-a.ttf'; end
    if use_overlay then return 'cache/momentum-xiview-v1-b.ttf'; end
end };
imgui.AddFontFromFileTTF = function(path, size)
    check(not atlas.Locked, 'Registration runs outside the UI frame');
    local face = { LegacySize = size, Sources = { {} } };
    function face:GetDebugName() return path:match('[^/]+$') .. ', 16px'; end
    atlas.Fonts[#atlas.Fonts + 1] = face;
    return face;
end
imgui.PushFont = function(face, size)
    emitted[#emitted + 1], sizes[#sizes + 1] = face, size;
end
local fonts = require('ui.fonts');
check(fonts.load_selected(base.style, 'config/') == false and not next(reads), 'A locked atlas defers both reading and registration');
atlas.Locked = false;
check(fonts.load_selected(base.style, 'config/') == true, 'Missing XI View finishes via Original FFXI');
check(reads['XI View'] == 1 and reads['Original FFXI'] == 1 and #atlas.Fonts == 1, 'Only the selected face and its fallback are tried');
check(atlas.Fonts[1].Sources[1].OversampleH == 1, 'Client font registration leaves glyphs at their own width');
check(fonts.reason('XI View'):find('Using Original FFXI', 1, true), 'Appearance explains the font fallback');
fonts.push_window(base.style, 18);
fonts.push(base.style.font, 13);
check(emitted[1] == atlas.Fonts[1] and emitted[2] == ashita_face, 'Settings and nested bar drawing use their own faces');
check(sizes[1] == 16 and sizes[2] == 13, 'Settings snap to the pixel grid and compact bar text keeps its size');
fonts.load_selected(base.style, 'config/');
check(reads['XI View'] == 1 and reads['Original FFXI'] == 1, 'Steady frames keep the existing fallback');

package.loaded['ui.fonts'] = nil;
fonts = require('ui.fonts');
use_overlay = true;
base.style.font = 'Original FFXI';
check(fonts.load_selected(base.style, 'config/'), 'Reload restores both requested native faces');
check(#atlas.Fonts == 2 and fonts.reason('XI View') == nil, 'Reload reuses the stock face and adds only the new overlay');
fonts.push_window(base.style, 18);
fonts.push(base.style.font, 13);
check(emitted[3] == atlas.Fonts[2] and emitted[4] == atlas.Fonts[1], 'Both native choices work independently');

imgui.GetStyle = function() return { FontScaleMain = 1.25, FontScaleDpi = 1 }; end;
fonts.push_bar('Ashita', 13);
check(sizes[5] * 1.25 == 13, 'Bar measurement and drawing use the same physical size under Ashita scaling');
fonts.push_window({ window_font = 'Ashita' }, 17);
check(sizes[6] * 1.25 == 21, 'Ordinary menu fonts use whole screen pixels');
fonts.push_window(base.style, 18);
check(sizes[7] * 1.25 == 16, 'Client menu font grid uses the physical size after scaling');
imgui.GetStyle = function() return { FontScaleMain = 2, FontScaleDpi = 1 }; end;
fonts.push_window(base.style, 26);
check(sizes[8] * 2 == 48, 'A high-DPI client font stays on the grid without being capped at 32 pixels');

local skin = require('ui.client_skin');
local assets = require('ui.client_assets');
local bit = require('bit');
local gauges = { original = { id = 101, width = 64, height = 64 }, xiview = { id = 102, width = 64, height = 64 } };
local pieces = { newtex = { id = 103, width = 128, height = 128 }, corner = { id = 104, width = 32, height = 32 },
    hfr1 = { id = 105, width = 32, height = 32, across = true }, vfr1 = { id = 106, width = 32, height = 32, down = true } };
assets.texture = function(kind, name)
    if name == 'gauge' then return gauges[kind]; end
    if kind == 'frame' then return pieces[name]; end
end;
ImDrawFlags_RoundCornersTopLeft, ImDrawFlags_RoundCornersTopRight = 16, 32;
ImDrawFlags_RoundCornersBottomLeft, ImDrawFlags_RoundCornersBottomRight = 64, 128;
local images, tints, rounded, flat = {}, {}, {}, 0;
local list = {
    AddImage = function(_, id, _, _, _, _, tint)
        images[#images + 1], tints[#tints + 1] = id, tint;
    end,
    AddImageRounded = function(_, id, first, last, uv1, uv2, tint, radius, corners)
        rounded[#rounded + 1] = { id = id, left = first[1], right = last[1], radius = radius, corners = corners };
        tints[#tints + 1] = tint;
    end,
    AddRectFilled = function() flat = flat + 1; end,
};
local rail = { x = 0, y = 0, width = 100, height = 3 };
local function draw_gauge(preset)
    check(theme.apply(base, preset), 'The skin is available in Appearance');
    images, tints, flat = {}, {}, 0;
    skin.rail(list, rail, 0.5, base.style.colors.fill, base.style.colors.divider, 'right', theme.gauge_art(preset));
end
draw_gauge('XI View');
check(#images == 4 and images[1] == 102, 'XI View draws the overlay gauge');
draw_gauge('Original FFXI');
check(#images == 4 and images[1] == 101, 'Original FFXI draws the stock gauge even with the overlay cached');
local function alpha(tint) return bit.rshift(tint, 24); end
local track_and_fill = table.concat(tints, ',');
base.style.opacity = 0.05;
draw_gauge('Original FFXI');
check(table.concat(tints, ',') == track_and_fill and alpha(tints[4]) == 255, 'Background opacity does not dim client progress art');

local body = { x = 0, y = 0, width = 129, height = 40 };
base.style.rounding, base.style.border = 0, true;
images, rounded, tints = {}, {}, {};
check(skin.background(list, base, body) and #images == 2 and #rounded == 0, 'Square client backgrounds still use the original texture tiles');
check(alpha(tints[1]) == 13, 'Low background opacity applies to the client background');
check(skin.border(list, base, body) and images[3] == 104 and tints[3] == theme.u32(base.style.colors.border),
    'Square client frames retain the corner sprite and their own opacity');
base.style.rounding = 12;
images, rounded, tints = {}, {}, {};
check(skin.background(list, base, body) and #rounded == 2, 'Roundness rounds both outer sides of a tiled background');
check(rounded[1].radius == 12 and rounded[1].corners == 80 and rounded[2].corners == 160,
    'Only the four exterior corners use the chosen radius');
check(rounded[1].right == rounded[2].left and rounded[2].right - rounded[2].left >= 13,
    'A one-pixel final tile is rebalanced so the right corners stay full size');
check(not skin.border(list, base, body), 'Rounded client bars use a matching conventional outline instead of square sprites');

check(base.style.font == 'Original FFXI' and base.style.window_font == 'XI View', 'The stock skin preserves the chosen fonts');
gauges.original = nil;
draw_gauge('Original FFXI');
check(#images == 0 and flat == 2, 'A missing stock gauge uses a flat rail even with the overlay cached');
check(skin.reason(base):find('regular progress line', 1, true), 'Stock fallback has its own Appearance explanation');

atlas.Fonts[2].Sources[1].OversampleH = 2;
package.loaded['ui.fonts'] = nil;
fonts = require('ui.fonts');
check(fonts.load_selected(base.style, 'config/'), 'Reload recovers a previously oversampled client face');
check(#atlas.Fonts == 3 and atlas.Fonts[3].Sources[1].OversampleH == 1, 'The atlas only reuses properly configured client faces');

return { count = count };
