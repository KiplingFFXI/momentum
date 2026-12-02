local imgui = require('imgui');
local fonts = {};
local faces = {};
local attempted = {};
local native = { ['Original FFXI'] = true, ['XI View'] = true };
local choices = { 'Ashita', 'Segoe UI', 'Arial', 'Tahoma', 'Verdana', 'Calibri', 'Consolas', 'Original FFXI', 'XI View' };
local window_choices = { 'Match bar' };
for _, name in ipairs(choices) do window_choices[#window_choices + 1] = name; end
local files = { ['Segoe UI'] = 'segoeui.ttf', Arial = 'arial.ttf', Tahoma = 'tahoma.ttf',
    Verdana = 'verdana.ttf', Calibri = 'calibri.ttf', Consolas = 'consola.ttf' };
local default_face;

function fonts.names() return choices; end
function fonts.window_names() return window_choices; end
function fonts.is_client(name) return native[name] == true; end

function fonts.window_name(style)
    if not style.window_font or style.window_font == 'Match bar' then return style.font; end
    return style.window_font;
end

local function atlas_face(atlas, path)
    -- Generated filenames identify the source pixels, so a reload can reuse its atlas entry.
    local filename = path:match('[^/\\]+$');
    local list = atlas.Fonts;
    for index = 1, #list do
        local face = list[index];
        if face.LegacySize == 16 and face:GetDebugName():find(filename, 1, true)
            and face.Sources[1].OversampleH == 1 then return face; end
    end
end

local function native_face(name, folder, atlas)
    local path = require('ui.client_fonts').path(name, folder);
    if not path then return nil; end
    local listed, face = pcall(atlas_face, atlas, path);
    if listed and face then return face; end
    face = imgui.AddFontFromFileTTF(path, 16);
    if face then
        pcall(function() face.Sources[1].OversampleH = 1; end);
    end
    return face;
end

-- Load the selected font between frames. Ashita needs no extra font.
function fonts.load(name, folder)
    local file = files[name];
    if (file == nil and not native[name]) or attempted[name] then return true; end
    local io = imgui.GetIO();
    if io and io.Fonts and io.Fonts.Locked == true then return false; end
    attempted[name] = true;
    if native[name] then
        local ok, face = pcall(native_face, name, folder, io and io.Fonts);
        if ok then faces[name] = face; end
        if name == 'XI View' and not faces[name] then return fonts.load('Original FFXI', folder); end
    else
        local path = (os.getenv('WINDIR') or 'C:\\Windows') .. '\\Fonts\\' .. file;
        if not ashita.fs.exists(path) then return true; end
        local ok, face = pcall(imgui.AddFontFromFileTTF, path, 18);
        if (ok) then faces[name] = face; end
    end
    return true;
end

function fonts.load_selected(style, folder)
    if not fonts.load(style.font, folder) then return false; end
    local name = fonts.window_name(style);
    return name == style.font or fonts.load(name, folder);
end

local function current_default()
    local io = imgui.GetIO();
    return io.FontDefault or (io.Fonts and io.Fonts.Fonts[1]) or imgui.GetFont();
end

function fonts.effective_name(name)
    if faces[name] then return name; end
    if name == 'XI View' and faces['Original FFXI'] then return 'Original FFXI'; end
    return 'Ashita';
end

function fonts.push(name, size)
    if not default_face then
        local ok, face = pcall(current_default);
        default_face = ok and face or imgui.GetFont();
    end
    local face = faces[fonts.effective_name(name)] or default_face;
    imgui.PushFont(face, size or 18);
    return true;
end

local function style_scales()
    local style = imgui.GetStyle();
    return style.FontScaleMain, style.FontScaleDpi;
end

local function font_scale()
    local ok, main, dpi = pcall(style_scales);
    local scale = ok and type(main) == 'number' and type(dpi) == 'number' and main * dpi or 1;
    if scale ~= scale or scale <= 0 or scale == math.huge then return 1; end
    return scale;
end

-- The bar fits a pixel height. Keep its measured and drawn font at the same on-screen size.
function fonts.push_bar(name, size)
    local pushed = fonts.push(name, size / font_scale());
    return pushed, imgui.GetFontSize();
end

function fonts.push_window(style, size)
    local name = fonts.effective_name(fonts.window_name(style));
    local scale = font_scale();
    local pixels = (size or 18) * scale;
    if native[name] then
        -- The client glyphs sit on a 16-pixel grid.
        pixels = math.max(16, math.floor((pixels + 8) / 16) * 16);
    else
        pixels = math.max(1, math.floor(pixels + 0.5));
    end
    return fonts.push(name, pixels / scale);
end

function fonts.pop(pushed)
    if (pushed) then imgui.PopFont(); end
end

function fonts.reason(name)
    if not attempted[name] or faces[name] then return nil; end
    return name .. ' font unavailable. Using ' .. fonts.effective_name(name) .. '.';
end

function fonts.failed(name) return (files[name] ~= nil or native[name] == true) and faces[name] == nil; end

return fonts;
