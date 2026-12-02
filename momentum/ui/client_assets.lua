local assets = {};
local MAX_FILE, MAX_CHUNKS, MAX_TEXTURE = 16 * 1024 * 1024, 4096, 4 * 1024 * 1024;
local names = { newtex = 'menu    newtex  ', corner = 'menu    corner  ', hfr1 = 'menu    hfr1    ',
    vfr1 = 'menu    vfr1    ', gauge = 'menu    gauge   ', moji = 'font    moji    ' };
local kinds = { frame = { 'newtex', 'corner', 'hfr1', 'vfr1' }, original = { 'moji', 'gauge' }, xiview = { 'moji', 'gauge' } };
local drawing = { frame = kinds.frame, original = { 'gauge' }, xiview = { 'gauge' } };
local sizes = { newtex = 128, corner = 32, hfr1 = 32, vfr1 = 32, gauge = 64 };
local state, platform, native_platform, roots = {}, nil, nil, nil;
local generation = 0;
local device;

local function finite(value)
    return type(value) == 'number' and value == value and value ~= math.huge and value ~= -math.huge;
end

local function index(object, key) return object[key]; end
local function call(object, key, ...)
    if object == nil then return nil; end
    local ok, fn = pcall(index, object, key);
    if not ok or type(fn) ~= 'function' then return nil; end
    local done, value = pcall(fn, object, ...);
    if done then return value; end
end

local function path(value)
    if type(value) ~= 'string' or value == '' or #value > 4096 or value:find('%z') then return nil; end
    return value:gsub('\\', '/'):gsub('/+$', '');
end

local function join(root, suffix)
    root = path(root);
    return root and root .. '/' .. suffix or nil;
end

local function absolute(value)
    return value:match('^%a:/') ~= nil or value:sub(1, 1) == '/';
end

local function u32(data, at)
    local a, b, c, d = data:byte(at, at + 3);
    if d then return a + b * 256 + c * 65536 + d * 16777216; end
end

local function le32(value)
    return string.char(value % 256, math.floor(value / 256) % 256, math.floor(value / 65536) % 256, math.floor(value / 16777216) % 256);
end

local function dds(data, start, finish, name)
    if finish - start < 68 or data:byte(start) ~= 0xA1 or u32(data, start + 17) ~= 40 then
        return nil, 'Unsupported texture header.';
    end
    local width, height = u32(data, start + 21), u32(data, start + 25);
    if not width or not height or width < 1 or height < 1 or width > 2048 or height > 2048 then
        return nil, 'Texture dimensions are outside the supported range.';
    end
    local offset, format;
    for _, at in ipairs({ start + 57, start + 61 }) do
        local tag = data:sub(at, at + 3);
        if tag == '1TXD' or tag == '3TXD' or tag == '5TXD' then offset, format = at, tag:reverse(); break; end
    end
    if not offset then return nil, 'Unsupported texture compression.'; end
    local bytes = u32(data, offset + 4);
    local expected = math.ceil(width / 4) * math.ceil(height / 4) * (format == 'DXT1' and 8 or 16);
    if not bytes or bytes ~= expected or bytes > MAX_TEXTURE or offset + 11 + bytes > finish then
        return nil, 'The compressed texture is incomplete or has an invalid size.';
    end
    local first, last = offset + 12, offset + 11 + bytes;
    local pixels;
    if name == 'moji' then
        if width ~= 1024 or height ~= 2048 or format ~= 'DXT3' then
            return nil, 'The ordinary client font texture is missing or unsupported.';
        end
        -- Keep the printable characters and both filtering edges from the original atlas.
        local row = width * 4;
        pixels = data:sub(first, first + row * 9 - 1) .. string.rep('\0', row * 6) .. data:sub(last - row + 1, last);
        height, bytes = 64, #pixels;
    else
        pixels = data:sub(first, last);
    end
    local header = 'DDS ' .. le32(124) .. le32(0x81007) .. le32(height) .. le32(width) .. le32(bytes)
        .. le32(0) .. le32(1) .. string.rep('\0', 44) .. le32(32) .. le32(4) .. format
        .. string.rep('\0', 20) .. le32(0x1000) .. string.rep('\0', 16);
    return { width = width, height = height, format = format, dds = header .. pixels };
end

-- Read only these named textures. A damaged sibling never supplies substitute artwork.
function assets.parse(data, kind)
    if not kinds[kind] then return nil, 'Unknown client artwork selection.'; end
    if type(data) ~= 'string' or #data < 16 or #data > MAX_FILE then return nil, 'Invalid or oversized DAT file.'; end
    local wanted, seen, result = {}, {}, { textures = {}, errors = {} };
    for _, name in ipairs(kinds[kind]) do wanted[names[name]] = name; end
    local at, count = 1, 0;
    while at <= #data do
        count = count + 1;
        if count > MAX_CHUNKS or at + 15 > #data then return nil, 'Invalid DAT chunk count or header.'; end
        local packed = u32(data, at + 4);
        local tag, size = packed % 128, math.floor(packed / 128) % 524288 * 16;
        if size < 16 or at + size - 1 > #data then return nil, 'A DAT chunk extends beyond the file.'; end
        if tag == 0x20 and size >= 33 then
            local name = wanted[data:sub(at + 17, at + 32)];
            if name then
                if seen[name] then
                    result.textures[name], result.errors[name] = nil, 'Duplicate selected texture in the DAT file.';
                else
                    seen[name] = true;
                    local raw, why = dds(data, at + 16, at + size - 1, name);
                    if raw and sizes[name] and (raw.width ~= sizes[name] or raw.height ~= sizes[name]) then
                        raw, why = nil, 'Client artwork dimensions do not match this display.';
                    end
                    result.textures[name], result.errors[name] = raw, why;
                end
            end
        end
        at = at + size;
    end
    for _, name in ipairs(kinds[kind]) do
        if not result.textures[name] and not result.errors[name] then result.errors[name] = 'The selected client texture is missing.'; end
    end
    return result;
end

local function u16(data, at)
    local a, b = data:byte(at, at + 1);
    return a + b * 256;
end

local function widen(value)
    local r, g, b = math.floor(value / 2048), math.floor(value / 32) % 64, value % 32
    return r * 8 + math.floor(r / 4), g * 4 + math.floor(g / 16), b * 8 + math.floor(b / 4)
end

-- weight parts in parts of the second end color, the rest of the first, packed as one number.
local function blend(first, second, weight, parts)
    local r0, g0, b0 = widen(first)
    local r1, g1, b1 = widen(second)
    local keep = parts - weight
    local r = math.floor((keep * r0 + weight * r1) / parts + 0.5)
    local g = math.floor((keep * g0 + weight * g1) / parts + 0.5)
    local b = math.floor((keep * b0 + weight * b1) / parts + 0.5)
    return (r * 256 + g) * 256 + b
end

-- Every texel of a DXT1, DXT3 or DXT5 texture as one number, its color and alpha packed, row by row from the top, as
-- the formats define their blocks. nil for data too short.
local function texels(raw)
    local width, height, dds, format = raw.width, raw.height, raw.dds, raw.format
    local size, wide = format == 'DXT1' and 8 or 16, math.ceil(width / 4)
    if type(dds) ~= 'string' or #dds < 128 + wide * math.ceil(height / 4) * size then return nil end
    local out, colors, alphas = {}, {}, {}
    for block = 0, wide * math.ceil(height / 4) - 1 do
        local at = 129 + block * size
        local color_at = format == 'DXT1' and at or at + 8
        local c0, c1 = u16(dds, color_at), u16(dds, color_at + 2)
        -- A DXT1 block whose first end color isn't the greater has three colors, and its fourth index is see-through.
        local three_colors = format == 'DXT1' and c0 <= c1
        colors[1], colors[2] = blend(c0, c1, 0, 1), blend(c0, c1, 1, 1)
        if three_colors then colors[3], colors[4] = blend(c0, c1, 1, 2), 0
        else colors[3], colors[4] = blend(c0, c1, 1, 3), blend(c0, c1, 2, 3) end
        if format == 'DXT5' then
            local a0, a1 = dds:byte(at, at + 1)
            alphas[0], alphas[1] = a0, a1
            local steps = a0 > a1 and 7 or 5
            for i = 1, steps - 1 do alphas[i + 1] = math.floor(((steps - i) * a0 + i * a1) / steps + 0.5) end
            if steps == 5 then alphas[6], alphas[7] = 0, 255 end
        end
        for texel = 0, 15 do
            local x, y = block % wide * 4 + texel % 4, math.floor(block / wide) * 4 + math.floor(texel / 4)
            local index = math.floor(dds:byte(color_at + 4 + math.floor(texel / 4)) / 4 ^ (texel % 4)) % 4
            local alpha = 255
            if three_colors and index == 3 then alpha = 0
            elseif format == 'DXT3' then
                alpha = math.floor(u16(dds, at + math.floor(texel / 4) * 2) / 16 ^ (texel % 4)) % 16 * 17
            elseif format == 'DXT5' then
                local half = texel < 8 and at + 2 or at + 5
                local bits = dds:byte(half) + dds:byte(half + 1) * 256 + dds:byte(half + 2) * 65536
                alpha = alphas[math.floor(bits / 8 ^ (texel % 8)) % 8]
            end
            if x < width and y < height then out[y * width + x + 1] = colors[index + 1] * 256 + alpha end
        end
    end
    return out
end

-- Whether each row of a texture is one color all the way across, and each column one color all the way down. The skin
-- draws a frame edge whose art is the same along its length as one stretched piece, which draws what its tiles would.
local function evenness(raw)
    local values = texels(raw)
    if not values then return false, false end
    local width, across, down = raw.width, true, true
    for i = 1, #values do
        local x, y = (i - 1) % width, math.floor((i - 1) / width)
        across = across and values[i] == values[y * width + 1]
        down = down and values[i] == values[x + 1]
    end
    return across, down
end

local function native()
    if native_platform then return native_platform; end
    local api = {};
    native_platform = api;
    local ok, ffi = pcall(require, 'ffi');
    local kernel;
    if ok and ffi.os == 'Windows' then
        for _, declaration in ipairs({
            'void* __stdcall GetModuleHandleW(const unsigned short*);',
            'unsigned long __stdcall GetModuleFileNameW(void*, unsigned short*, unsigned long);',
            'int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char*, int, unsigned short*, int);',
            'int __stdcall WideCharToMultiByte(unsigned int, unsigned long, const unsigned short*, int, char*, int, const char*, int*);',
            'void* __stdcall CreateFileW(const unsigned short*, unsigned long, unsigned long, void*, unsigned long, unsigned long, void*);',
            'int __stdcall GetFileSizeEx(void*, int64_t*);',
            'int __stdcall ReadFile(void*, void*, unsigned long, unsigned long*, void*);',
            'int __stdcall CloseHandle(void*);',
        }) do pcall(ffi.cdef, declaration); end
        local loaded, value = pcall(ffi.load, 'kernel32');
        if loaded then kernel = value; end
    end
    local function wide(text)
        if not kernel or not path(text) then return nil; end
        for _, page in ipairs({ 65001, 0 }) do
            local flags = page == 65001 and 8 or 0;
            local count = kernel.MultiByteToWideChar(page, flags, text, #text, nil, 0);
            if count > 0 and count <= 4096 then
                local out = ffi.new('unsigned short[?]', count + 1);
                if kernel.MultiByteToWideChar(page, flags, text, #text, out, count) == count then return out; end
            end
        end
    end
    local function module_root()
        if not kernel then return nil; end
        local module = kernel.GetModuleHandleW(wide('FFXiMain.dll'));
        if module == nil or module == ffi.NULL then return nil; end
        local buffer = ffi.new('unsigned short[4096]');
        local count = kernel.GetModuleFileNameW(module, buffer, 4096);
        if count == 0 or count >= 4096 then return nil; end
        local length = kernel.WideCharToMultiByte(65001, 0, buffer, count, nil, 0, nil, nil);
        if length <= 0 or length > 16384 then return nil; end
        local utf8 = ffi.new('char[?]', length);
        if kernel.WideCharToMultiByte(65001, 0, buffer, count, utf8, length, nil, nil) ~= length then return nil; end
        local filename = path(ffi.string(utf8, length));
        return filename and filename:match('^(.*)/[^/]+$') or nil;
    end
    api.game_root = function()
        local success, root = pcall(module_root);
        if success and root then return root; end
        local dat = path(call(call(AshitaCore, 'GetResourceManager'), 'GetFilePath', 14));
        if dat then
            local ending = dat:lower():match('()/rom/%d+/%d+%.dat$');
            if ending then return dat:sub(1, ending - 1); end
        end
        local configuration = call(AshitaCore, 'GetConfigurationManager');
        local language = tonumber(call(configuration, 'GetInt32', 'boot', 'ashita.language', 'playonline', 2)) or 2;
        if language > 4 or language < 0 then language = 2; elseif language == 4 then language = 3; end
        local lookup = ashita and ashita.fs and (ashita.fs.get_install_dir or ashita.fs.get_install_directory);
        if type(lookup) == 'function' then
            local found, value = pcall(lookup, language, 1);
            if found then return path(value); end
        end
    end;
    api.ashita_root = function() return path(call(AshitaCore, 'GetInstallPath')); end;
    api.device = function() return call(AshitaCore, 'GetDirect3DDevice'); end;
    -- Open the exact file with the wide API, without redirecting stock artwork through an overlay.
    api.read = function(filename, limit)
        if not kernel then return nil, 'Direct Windows file reads are unavailable.'; end
        local name = wide(filename);
        if not name then return nil, 'The client artwork path is unavailable.'; end
        local handle = kernel.CreateFileW(name, 0x80000000, 7, nil, 3, 0x80, nil);
        if handle == nil or handle == ffi.NULL or tonumber(ffi.cast('intptr_t', handle)) == -1 then
            return nil, 'The client artwork file could not be opened.';
        end
        local success, bytes, why = pcall(function()
            local length = ffi.new('int64_t[1]');
            if kernel.GetFileSizeEx(handle, length) == 0 then return nil, 'The client artwork size could not be read.'; end
            local size = tonumber(length[0]);
            if size < 1 or size > limit then return nil, 'The client artwork file is empty or exceeds the size limit.'; end
            local buffer, actual = ffi.new('uint8_t[?]', size), ffi.new('unsigned long[1]');
            if kernel.ReadFile(handle, buffer, size, actual, nil) == 0 or tonumber(actual[0]) ~= size then
                return nil, 'The client artwork file could not be read completely.';
            end
            return ffi.string(buffer, size);
        end);
        kernel.CloseHandle(handle);
        if not success then return nil, 'The client artwork read failed.'; end
        return bytes, why;
    end;
    api.upload = function(bytes, width, height)
        if not ok then return nil, 'The texture interface is unavailable.'; end
        local loaded, d3d = pcall(require, 'd3d8');
        if not loaded then return nil, 'The texture interface is unavailable.'; end
        local device = d3d.get_device();
        if device == nil or device == ffi.NULL then return nil, 'The display device is not ready.'; end
        local out = ffi.new('IDirect3DTexture8*[1]');
        local result = ffi.C.D3DXCreateTextureFromFileInMemoryEx(device, bytes, #bytes, width, height, 1, 0,
            ffi.C.D3DFMT_A8R8G8B8, ffi.C.D3DPOOL_MANAGED, 1, 1, 0, nil, nil, out);
        if result ~= ffi.C.S_OK or out[0] == ffi.NULL then
            if out[0] ~= ffi.NULL then out[0]:Release(); end
            return nil, 'The client texture could not be uploaded.';
        end
        local texture = out[0];
        return { id = tonumber(ffi.cast('uintptr_t', texture)), release = function()
            if texture ~= nil then texture:Release(); texture = nil; end
        end };
    end;
    return api;
end

local function read(api, filename, limit)
    if not filename then return nil, 'The client artwork path is unavailable.'; end
    local ok, bytes, why = pcall(api.read, filename, limit);
    if not ok then return nil, 'The client artwork read failed.'; end
    if type(bytes) ~= 'string' or #bytes > limit then return nil, why or 'The client artwork file could not be read.'; end
    return bytes;
end

local function overlay_path(api)
    if api.xiview_path then
        local ok, value = pcall(api.xiview_path);
        if ok and path(value) then return path(value); end
    end
    local configuration = call(AshitaCore, 'GetConfigurationManager');
    local root = path(call(configuration, 'GetString', 'pivot', 'settings', 'root_path'));
    local sections = call(configuration, 'GetSections', 'pivot');
    local runtime = type(sections) == 'string' and sections ~= '';
    local overlays = {};
    for i = 0, 63 do
        local name = call(configuration, 'GetString', 'pivot', 'overlays', tostring(i));
        if type(name) == 'string' and name ~= '' then overlays[#overlays + 1] = { index = i, name = name }; end
    end
    local ok, install = pcall(api.ashita_root);
    install = ok and path(install) or nil;
    if #overlays == 0 and not runtime then
        local contents = read(api, join(install, 'config/pivot/pivot.ini'), 65536);
        local section;
        for line in (contents or ''):gmatch('[^\r\n]+') do
            line = line:gsub('^\239\187\191', ''):match('^%s*(.-)%s*$');
            if line:sub(1, 1) ~= ';' and line:sub(1, 1) ~= '#' then
                local heading = line:match('^%[([^%]]+)%]$');
                if heading then section = heading:lower(); else
                    local key, value = line:match('^([^=]+)=(.*)$');
                    if key then
                        key, value = key:match('^%s*(.-)%s*$'):lower(), value:match('^%s*(.-)%s*$');
                        value = value:match('^"(.*)"$') or value;
                        if section == 'settings' and key == 'root_path' then root = path(value); end
                        local i = section == 'overlays' and tonumber(key) or nil;
                        if i and i >= 0 and i < 64 and i == math.floor(i) then overlays[#overlays + 1] = { index = i, name = value }; end
                    end
                end
            end
        end
    end
    root = root or join(install, 'polplugins/DATs');
    if root and not absolute(root) then root = join(install, root); end
    table.sort(overlays, function(a, b) return a.index < b.index; end);
    for _, overlay in ipairs(overlays) do
        local name = path(overlay.name);
        if name and not absolute(name) and not ('/' .. name .. '/'):find('/../', 1, true)
            and name:lower():gsub('[%s%p]', ''):match('^xiview') then
            return join(root, name .. '/ROM/119/51.DAT');
        end
    end
    return nil, 'No configured XI View artwork was found.';
end

local function load(kind)
    if not kinds[kind] then return nil; end
    if state[kind] then return state[kind]; end
    local held = { raw = {}, textures = {}, errors = {}, retry_at = 0, font_retry_at = 0, releases = {} };
    state[kind] = held;
    local api = platform or native();
    if not roots then
        local ok, game = pcall(api.game_root);
        roots = { game = ok and path(game) or nil };
    end
    local filename, why;
    if kind == 'xiview' then filename, why = overlay_path(api);
    else filename = join(roots.game, kind == 'frame' and 'ROM/0/14.DAT' or 'ROM/119/51.DAT'); end
    if not filename then held.reason = why or 'The client artwork folder is unavailable.'; return held; end
    local bytes;
    bytes, why = read(api, filename, MAX_FILE);
    local parsed;
    if bytes then parsed, why = assets.parse(bytes, kind); end
    if not parsed then held.reason = why; return held; end
    held.raw, held.errors = parsed.textures, parsed.errors;
    return held;
end

local function now()
    local clock = platform and platform.now or ashita and ashita.time and ashita.time.get_tick64;
    if type(clock) == 'function' then
        local ok, value = pcall(clock);
        if ok and finite(value) then return platform and platform.now and value or value / 1000; end
    end
    return os.clock();
end

-- Managed textures belong to the device that made them. The caller can check between frames and prepare again.
function assets.check_device()
    local api = platform or native();
    if type(api.device) ~= 'function' then return false; end
    local ok, current = pcall(api.device);
    if not ok or not finite(current) or current <= 0 then return false; end
    local changed = device ~= nil and device ~= current;
    if changed then assets.clear(); end
    device = current;
    return changed;
end

local function upload(held, name, raw, bytes, height)
    local api = platform or native();
    local ok, uploaded, why = pcall(api.upload, bytes, raw.width, height);
    if ok and type(uploaded) == 'table' and finite(uploaded.id) and uploaded.id > 0
        and uploaded.id <= 0xFFFFFFFF and uploaded.id == math.floor(uploaded.id) then
        local across, down;
        if name == 'hfr1' or name == 'vfr1' then across, down = evenness(raw); end
        held.textures[name] = { id = uploaded.id, width = raw.width, height = height, across = across, down = down };
        if type(uploaded.release) == 'function' then held.releases[#held.releases + 1] = uploaded.release; end
        held.errors[name] = nil;
        generation = generation + 1;
        return true;
    end
    if type(uploaded) == 'table' and type(uploaded.release) == 'function' then pcall(uploaded.release); end
    held.errors[name] = why or 'The client texture could not be uploaded.';
    return false;
end

-- Called between frames. Cached lookups below never open files, allocate textures, or retry a failure.
function assets.prepare(kind)
    local held = load(kind);
    if not held or held.reason then return false; end
    if held.ready then return true; end
    if held.exhausted then return false; end
    local instant, ready = now(), true;
    if instant < held.retry_at then return false; end
    local pending = false;
    for _, name in ipairs(drawing[kind]) do
        local raw = held.raw[name];
        if raw and not held.textures[name] then
            upload(held, name, raw, raw.dds, raw.height);
        end
        if not held.textures[name] then ready = false; end
        if raw and not held.textures[name] then pending = true; end
    end
    held.ready, held.exhausted = ready, not pending;
    if pending then held.retry_at = instant + 5; end
    return ready;
end

-- Explicit bitmap preparation. A gauge never requests a font texture, and the two uploads retry independently.
function assets.prepare_font(kind)
    if kind ~= 'original' and kind ~= 'xiview' then return false; end
    local held = load(kind);
    if held.reason then return false; end
    if held.textures.moji then return true; end
    local raw = held.raw.moji;
    if not raw then return false; end
    local instant = now();
    if instant < held.font_retry_at then return false; end
    if upload(held, 'moji', raw, raw.dds, raw.height) then return true; end
    held.font_retry_at = instant + 5;
    return false;
end

function assets.texture(kind, name)
    local held = state[kind];
    return held and held.textures[name] or nil;
end

-- This explicit preparation call needs no graphics device and makes no disk cache of its own.
function assets.font_pixels(kind)
    if kind ~= 'original' and kind ~= 'xiview' then return nil, 'Unknown client font selection.'; end
    local held = load(kind);
    return held.raw.moji, held.reason or held.errors.moji;
end

function assets.reason(kind, name)
    if not kinds[kind] then return 'Unknown client artwork selection.'; end
    local held = state[kind];
    if not held then return 'The selected client artwork has not been prepared.'; end
    if held.reason then return held.reason; end
    if name then
        if held.textures[name] then return nil; end
        return held.errors[name] or 'The selected client texture has not been uploaded.';
    end
    for _, key in ipairs(drawing[kind]) do
        if not held.textures[key] then return held.errors[key] or 'The client textures have not been uploaded.'; end
    end
end

function assets.generation() return generation; end

-- Call after drawing stops, and whenever the client replaces its Direct3D device.
function assets.clear()
    for _, held in pairs(state) do
        for _, release in ipairs(held.releases) do pcall(release); end
    end
    state, roots, device = {}, nil, nil;
    generation = generation + 1;
end

if MOMENTUM_TEST_MODE then
    function assets._set_platform_for_tests(value)
        assets.clear();
        platform = value;
    end
end

return assets;
