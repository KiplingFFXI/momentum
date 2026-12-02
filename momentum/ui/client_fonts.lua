local client_fonts = {};
local kinds = { ['Original FFXI'] = 'original', ['XI View'] = 'xiview', original = 'original', xiview = 'xiview' };
local names = { original = 'Original FFXI', xiview = 'XI View' };
local MAX_FONT = 1048576;
local GENERATOR = 1;
local TABLES = { 'OS/2', 'cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp', 'name', 'post' };
local serial = 0;
local storage;

local function u16(value)
    value = value % 65536;
    return string.char(math.floor(value / 256), value % 256);
end

local function u32(value)
    value = value % 4294967296;
    return u16(math.floor(value / 65536)) .. u16(value % 65536);
end

local function words(values)
    local out = {};
    for _, value in ipairs(values) do out[#out + 1] = u16(value); end
    return table.concat(out);
end

local function pad(value)
    return value .. string.rep('\0', (4 - #value % 4) % 4);
end

local function checksum(value)
    local sum = 0;
    value = pad(value);
    for at = 1, #value, 4 do
        local a, b, c, d = value:byte(at, at + 3);
        sum = (sum + a * 16777216 + b * 65536 + c * 256 + d) % 4294967296;
    end
    return sum;
end

local function supported(raw)
    return type(raw) == 'table' and raw.format == 'DXT3' and raw.width == 1024 and raw.height == 64
        and type(raw.dds) == 'string' and raw.dds:sub(1, 4) == 'DDS ' and raw.dds:sub(85, 88) == 'DXT3'
        and #raw.dds == 128 + raw.width * raw.height;
end

local function rgb565(value)
    return { math.floor(value / 2048) * 255 / 31, math.floor(value / 32) % 64 * 255 / 63, value % 32 * 255 / 31 };
end

-- Keep the bright core and softer grey edges. The client's dark shadow is separate from the letter.
local function ink_reader(raw)
    local blocks = {};
    return function(x, y)
        local block = math.floor(y / 4) * (raw.width / 4) + math.floor(x / 4);
        local index = y % 4 * 4 + x % 4;
        local byte = raw.dds:byte(129 + block * 16 + math.floor(index / 2));
        local alpha = index % 2 == 0 and byte % 16 or math.floor(byte / 16);
        if alpha < 8 then return 0; end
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
        local bright = math.max(color[1], color[2], color[3]);
        if bright < 128 then return 0; end
        local lit = bright / 255 * alpha / 15;
        return lit >= 224 / 255 and 1 or lit;
    end;
end

-- One outline per solid row run, or a centered square for a softer pixel. ImGui owns text layout and scaling.
local function outline(code, ink)
    if code == 32 then return '', 0, 0, 0, 8; end
    local index, rectangles = code - 32, {};
    local u, v = index % 64 * 16, math.floor(index / 64) * 16;
    local left, bottom, right, top = 16, 16, 0, 0;
    for y = 0, 15 do
        local start;
        for x = 0, 16 do
            local lit = x < 16 and ink(u + x, v + y) or 0;
            local filled = lit >= 1;
            if filled and not start then start = x; end
            if not filled and start then
                rectangles[#rectangles + 1] = { start * 64, y * 64, x * 64, (y + 1) * 64 };
                left, bottom, right, top = math.min(left, start), math.min(bottom, y), math.max(right, x), math.max(top, y + 1);
                start = nil;
            end
            if lit > 0 and not filled then
                local side = 2 * math.floor(32 * math.sqrt(lit) + 0.5);
                local inset = (64 - side) / 2;
                rectangles[#rectangles + 1] = { x * 64 + inset, y * 64 + inset, x * 64 + inset + side, y * 64 + inset + side };
                left, bottom, right, top = math.min(left, x), math.min(bottom, y), math.max(right, x + 1), math.max(top, y + 1);
            end
        end
    end
    if #rectangles == 0 then return nil; end
    local ends, xs, ys, last_x, last_y = {}, {}, {}, 0, 0;
    for i, rectangle in ipairs(rectangles) do
        ends[i] = u16(i * 4 - 1);
        for _, point in ipairs({ { rectangle[1], rectangle[4] }, { rectangle[1], rectangle[2] },
            { rectangle[3], rectangle[2] }, { rectangle[3], rectangle[4] } }) do
            local x, y = point[1], 13 * 64 - point[2];
            xs[#xs + 1], ys[#ys + 1] = u16(x - last_x), u16(y - last_y);
            last_x, last_y = x, y;
        end
    end
    return words({ #rectangles, left * 64, (13 - top) * 64, right * 64, (13 - bottom) * 64 })
        .. table.concat(ends) .. u16(0) .. string.rep('\1', #rectangles * 4)
        .. table.concat(xs) .. table.concat(ys), #rectangles * 4, #rectangles, left * 64, math.min(16, right + 1);
end

local function font_names(family)
    local labels = { { 1, family }, { 2, 'Regular' }, { 4, family }, { 6, family:gsub(' ', '') } };
    local records, strings, offset = {}, {}, 0;
    for _, label in ipairs(labels) do
        local text = label[2]:gsub('.', function(c) return '\0' .. c; end);
        records[#records + 1] = words({ 3, 1, 0x409, label[1], #text, offset });
        strings[#strings + 1], offset = text, offset + #text;
    end
    return words({ 0, #labels, 6 + #labels * 12 }) .. table.concat(records) .. table.concat(strings);
end

function client_fonts.generate(raw, name)
    local kind = kinds[name];
    if not kind then return nil, 'Choose Original FFXI or XI View.'; end
    if not supported(raw) then return nil, 'The client font texture is missing or unsupported.'; end
    local ink = ink_reader(raw);
    local glyphs, locations, metrics, length, points, contours = {}, {}, {}, 0, 0, 0;
    for glyph_index = 0, 95 do
        local code = glyph_index == 0 and 63 or glyph_index + 31;
        local data, count, rings, bearing, advance = outline(code, ink);
        if not data then return nil, 'The client font is missing a printable English character.'; end
        points, contours = math.max(points, count), math.max(contours, rings);
        locations[#locations + 1] = u32(length);
        glyphs[#glyphs + 1] = pad(data);
        metrics[#metrics + 1] = words({ advance * 64, bearing });
        length = length + #pad(data);
    end
    locations[#locations + 1] = u32(length);
    local segments = 4;
    local cmap = words({ 4, 16 + segments * 8, 0, segments * 2, 8, 2, 0 })
        .. words({ 126, 160, 65533, 65535, 0 }) .. words({ 32, 160, 65533, 65535 })
        .. words({ -31, -159, 35, 1 }) .. string.rep('\0', segments * 2);
    local tables = {
        ['OS/2'] = words({ 0, 512, 400, 5, 0, 650, 600, 0, 75, 650, 600, 0, 350, 50, 300, 0 })
            .. string.rep('\0', 10) .. u32(1) .. string.rep('\0', 12) .. 'MOMT'
            .. words({ 64, 32, 65533, 832, -192, 0, 832, 192 }),
        cmap = words({ 0, 1, 3, 1 }) .. u32(12) .. cmap,
        glyf = table.concat(glyphs),
        head = u32(0x10000) .. u32(0x10000) .. u32(0) .. u32(0x5F0F3CF5) .. words({ 3, 1024 })
            .. string.rep('\0', 16) .. words({ 0, -192, 1024, 832, 0, 16, 2, 1, 0 }),
        hhea = u32(0x10000) .. words({ 832, -192, 0, 1024, 0, 0, 1024, 1, 0, 0, 0, 0, 0, 0, 0, 96 }),
        hmtx = table.concat(metrics), loca = table.concat(locations),
        maxp = u32(0x10000) .. words({ 96, points, contours, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0 }),
        name = font_names('Momentum ' .. names[kind]),
        post = u32(0x30000) .. u32(0) .. words({ -128, 64 }) .. string.rep('\0', 20),
    };
    local tags, directory, data = {}, {}, {};
    for tag in pairs(tables) do tags[#tags + 1] = tag; end
    table.sort(tags);
    local offset, head_offset = 12 + #tags * 16;
    for _, tag in ipairs(tags) do
        local value = tables[tag];
        directory[#directory + 1] = tag .. u32(checksum(value)) .. u32(offset) .. u32(#value);
        data[#data + 1] = pad(value);
        if tag == 'head' then head_offset = offset; end
        offset = offset + #pad(value);
    end
    local output = u32(0x10000) .. words({ #tags, 128, 3, #tags * 16 - 128 }) .. table.concat(directory) .. table.concat(data);
    if #output > MAX_FONT then return nil, 'The generated client font exceeded its size limit.'; end
    return output:sub(1, head_offset + 8) .. u32(0xB1B0AFBA - checksum(output)) .. output:sub(head_offset + 13);
end

local function read_plain(path)
    local file = io.open(path, 'rb');
    if not file then return nil; end
    local ok, value = pcall(file.read, file, MAX_FONT + 1);
    local closed, result = pcall(file.close, file);
    return ok and closed and result and type(value) == 'string' and #value <= MAX_FONT and value or nil;
end

local function native_storage(ffi)
    local paths = require('core.sound_paths');
    local system = paths.library();
    if not system then return nil; end
    pcall(ffi.cdef, [[
        void* __stdcall momentum_font_open(const uint16_t*, uint32_t, uint32_t, void*, uint32_t, uint32_t, void*) __asm__("CreateFileW");
        int __stdcall momentum_font_length(void*, int64_t*) __asm__("GetFileSizeEx");
        int __stdcall momentum_font_read(void*, void*, uint32_t, uint32_t*, void*) __asm__("ReadFile");
        int __stdcall momentum_font_write(void*, const void*, uint32_t, uint32_t*, void*) __asm__("WriteFile");
        int __stdcall momentum_font_close(void*) __asm__("CloseHandle");
        int __stdcall momentum_font_remove(const uint16_t*) __asm__("DeleteFileW");
        int __stdcall momentum_font_move(const uint16_t*, const uint16_t*, uint32_t) __asm__("MoveFileExW");
        uint32_t __stdcall momentum_font_process(void) __asm__("GetCurrentProcessId");
    ]]);
    local available, open = pcall(function() return system.momentum_font_open; end);
    if not available or not open then return nil; end

    local function handle(path, access, share, disposition)
        local opened = open(path, access, share, nil, disposition, 0x80, nil);
        if opened ~= nil and tonumber(ffi.cast('intptr_t', opened)) ~= -1 then return opened; end
    end

    return {
        path = paths.utf8,
        make_folder = paths.make_folder,
        process = system.momentum_font_process,
        read = function(path)
            local wide = paths.wide(system, path);
            local file = wide and handle(wide, 0x80000000, 7, 3);
            if not file then return nil; end
            local ok, bytes = pcall(function()
                local length, count = ffi.new('int64_t[1]'), ffi.new('uint32_t[1]');
                if system.momentum_font_length(file, length) == 0 then return nil; end
                local size = tonumber(length[0]);
                if size <= 0 or size > MAX_FONT then return nil; end
                local buffer = ffi.new('char[?]', size);
                if system.momentum_font_read(file, buffer, size, count, nil) ~= 0 and tonumber(count[0]) == size then
                    return ffi.string(buffer, size);
                end
            end);
            local closed = system.momentum_font_close(file) ~= 0;
            return ok and closed and bytes or nil;
        end,
        write = function(path, temp, bytes)
            local target, source = paths.wide(system, path), paths.wide(system, temp);
            if not target or not source then return false; end
            local count = ffi.new('uint32_t[1]');
            local file = handle(source, 0x40000000, 0, 1);
            if not file then return false; end
            local ok, result = pcall(system.momentum_font_write, file, bytes, #bytes, count, nil);
            local closed = system.momentum_font_close(file) ~= 0;
            if ok and result ~= 0 and closed and tonumber(count[0]) == #bytes
                and system.momentum_font_move(source, target, 9) ~= 0 then return true; end
            system.momentum_font_remove(source);
            return false;
        end,
    };
end

local function portable_storage()
    return {
        path = function(path) return path; end,
        make_folder = function(folder)
            if ashita.fs.exists(folder) then return true; end
            local create = ashita.fs.create_directory or ashita.fs.create_dir;
            local ok, made = pcall(create, folder);
            return (ok and (made == true or type(made) == 'number' and made ~= 0)) or ashita.fs.exists(folder);
        end,
        process = function() return 0; end,
        read = read_plain,
        write = function(path, temp, bytes)
            local file = io.open(temp, 'wb');
            if not file then return false; end
            local wrote, result = pcall(file.write, file, bytes);
            local closed, closing = pcall(file.close, file);
            if wrote and result and closed and closing and read_plain(temp) == bytes and os.rename(temp, path) then return true; end
            os.remove(temp);
            return false;
        end,
    };
end

local function files()
    if not storage then
        local ffi = require('ffi');
        storage = (ffi.os == 'Windows' and native_storage(ffi)) or portable_storage();
    end
    return storage;
end

local function word(bytes, at)
    local a, b = bytes:byte(at, at + 1);
    return a * 256 + b;
end

local function long(bytes, at)
    return word(bytes, at) * 65536 + word(bytes, at + 2);
end

-- Validate every generated table and the whole file before giving it to the font loader.
local function intact(bytes)
    if type(bytes) ~= 'string' or #bytes < 172 or #bytes > MAX_FONT or #bytes % 4 ~= 0
        or long(bytes, 1) ~= 0x10000 or word(bytes, 5) ~= #TABLES then return false; end
    local found = {};
    for index = 0, #TABLES - 1 do
        local at = 13 + index * 16;
        local tag, offset, length = bytes:sub(at, at + 3), long(bytes, at + 8), long(bytes, at + 12);
        if found[tag] or offset < 172 or offset % 4 ~= 0 or offset + length > #bytes then return false; end
        local value = bytes:sub(offset + 1, offset + length);
        if tag == 'head' then
            if length < 54 then return false; end
            value = value:sub(1, 8) .. '\0\0\0\0' .. value:sub(13);
        end
        if checksum(value) ~= long(bytes, at + 4) then return false; end
        found[tag] = true;
    end
    for _, tag in ipairs(TABLES) do if not found[tag] then return false; end end
    return checksum(bytes) == 0xB1B0AFBA;
end

-- This check is for Momentum's generated fonts, not arbitrary custom font files.
function client_fonts.check(path)
    if type(path) ~= 'string' then return false, 'The cached client font path is unavailable.'; end
    if not intact(files().read(path)) then return false, 'The cached client font is missing or damaged.'; end
    return true;
end

local function digest(text)
    local a, b, c = 1, 0, 0;
    for at = 1, #text do
        local byte = text:byte(at);
        a = (a + byte) % 65521; b = (b + a) % 65521;
        c = (c * 31 + byte) % 4294967291;
    end
    return ('%08x%04x'):format(b * 65536 + a, c % 65536);
end

local function cache(io, bytes, path, folder)
    if not io.make_folder(folder) then return nil, 'The local client-font cache could not be created.'; end
    serial = serial + 1;
    local temp = path .. '.' .. tonumber(io.process()) .. '.' .. serial .. '.tmp';
    if not io.write(path, temp, bytes) then return nil, 'The local client font could not be cached.'; end
    return path;
end

-- Called between frames by the font loader. This helper never changes ImGui's atlas or enumerates directories.
function client_fonts.path(name, folder)
    local kind = kinds[name];
    if not kind then return nil, 'Choose Original FFXI or XI View.'; end
    if type(folder) ~= 'string' or folder == '' or #folder > 2048 or folder:find('[%c]') then
        return nil, 'The Momentum settings folder is unavailable.';
    end
    local assets = require('ui.client_assets');
    local ok, raw, why = pcall(assets.font_pixels, kind);
    if not ok then return nil, 'The client font could not be read.'; end
    if not supported(raw) then return nil, why or 'The client font texture is missing or unsupported.'; end
    -- Printable English occupies the top two cell rows. Unused characters cannot change this generated font.
    local key = digest('generator ' .. GENERATOR .. '|' .. kind .. '|' .. raw.dds:sub(129, 128 + raw.width * 32));
    local io = files();
    folder = io.path(folder);
    if not folder then return nil, 'The Momentum settings folder is unavailable.'; end
    -- Ashita's ImGui file loader expects UTF-8 and converts the path to UTF-16 on Windows.
    local where = folder:gsub('\\', '/'):gsub('/+$', '') .. '/cache/client-fonts';
    local path = where .. '/momentum-' .. kind .. '-v1-' .. key .. '.ttf';
    if intact(io.read(path)) then return path; end
    local made, bytes, problem = pcall(client_fonts.generate, raw, names[kind]);
    if not made or not bytes then return nil, made and problem or 'The client font could not be made.'; end
    return cache(io, bytes, path, where);
end

return client_fonts;
