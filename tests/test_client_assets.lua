local assets = require('ui.client_assets');
local count = 0;
local function check(value, label) count = count + 1; assert(value, label); end
local function equal(value, expected, label) check(value == expected, label .. ': ' .. tostring(value)); end
local function le32(value)
    return string.char(value % 256, math.floor(value / 256) % 256, math.floor(value / 65536) % 256, math.floor(value / 16777216) % 256);
end
local function chunk(kind, payload)
    local length = math.ceil((16 + #payload) / 16) * 16;
    return 'TEST' .. le32(length / 16 * 128 + kind) .. string.rep('\0', 8) .. payload .. string.rep('\0', length - 16 - #payload);
end
local names = { newtex = 'menu    newtex  ', corner = 'menu    corner  ', hfr1 = 'menu    hfr1    ',
    vfr1 = 'menu    vfr1    ', gauge = 'menu    gauge   ', moji = 'font    moji    ' };
local function texture(name, width, height, format, data)
    format = format or 'DXT1';
    data = data or string.rep('\0', math.ceil(width / 4) * math.ceil(height / 4) * (format == 'DXT1' and 8 or 16));
    return chunk(0x20, string.char(0xA1) .. names[name] .. le32(40) .. le32(width) .. le32(height)
        .. string.rep('\0', 28) .. format:reverse() .. le32(#data) .. le32(0) .. data);
end
local frame_parts = { texture('newtex', 128, 128), texture('corner', 32, 32), texture('hfr1', 32, 32), texture('vfr1', 32, 32) };
local frame = table.concat(frame_parts);
local font = texture('moji', 1024, 2048, 'DXT3') .. texture('gauge', 64, 64);
local parsed = assets.parse(frame, 'frame');
equal(parsed.textures.newtex.width, 128, 'Frame dimensions retained');
equal(parsed.textures.corner.dds:sub(1, 4), 'DDS ', 'Textures get standard DDS headers');
equal(parsed.textures.hfr1.format, 'DXT1', 'Compression retained');
equal(parsed.textures.gauge, nil, 'Unrequested art is excluded');
for _, bad in ipairs({ frame:sub(1, -2), string.rep('\0', 16), string.rep(chunk(0, ''), 4097), string.rep('x', 16 * 1024 * 1024 + 1) }) do
    equal(assets.parse(bad, 'frame'), nil, 'Malformed or oversized containers rejected');
end
equal(assets.parse({}, 'frame'), nil, 'Non-string rejected');
equal(assets.parse(frame, 'unknown'), nil, 'Unknown kind rejected');
parsed = assets.parse(frame .. frame_parts[2] .. frame_parts[2], 'frame');
equal(parsed.textures.corner, nil, 'Repeated selected texture cannot become valid again');
check(parsed.errors.corner ~= nil and parsed.textures.newtex ~= nil, 'Bad sibling keeps its own reason');
parsed = assets.parse(texture('gauge', 32, 32), 'original');
equal(parsed.textures.gauge, nil, 'Wrong gauge dimensions rejected');
parsed = assets.parse(texture('gauge', 64, 64, 'BAD!'), 'original');
check(parsed.errors.gauge ~= nil, 'Unknown compression rejected');
parsed = assets.parse(texture('gauge', 64, 64, 'DXT3', 'short'), 'original');
check(parsed.errors.gauge ~= nil, 'Compressed-size mismatch rejected');
parsed = assets.parse(texture('moji', 1024, 2048, 'DXT1'), 'original');
check(parsed.errors.moji ~= nil, 'Unsupported font format rejected');

local game, install = 'C:/Client Root', 'C:/Ashita Root';
local files, reads, uploads, released, instant, current_device, clocks, device_reads;
local api;
local function fixture()
    assets.clear();
    files = {
        [game .. '/ROM/0/14.DAT'] = frame,
        [game .. '/ROM/119/51.DAT'] = font,
        [install .. '/config/pivot/pivot.ini'] = '\239\187\191[settings]\r\nroot_path="polplugins/DATs"\r\n'
            .. '[overlays]\r\n0=EraDATs\r\n3=XiView-Alternate\r\n1="XiView-Standard"\r\n',
        [install .. '/polplugins/DATs/XiView-Standard/ROM/119/51.DAT'] = font,
    };
    reads, uploads, released, instant, current_device, clocks, device_reads = 0, 0, 0, 0, 10, 0, 0;
    api = {
        game_root = function() return game; end,
        ashita_root = function() return install; end,
        read = function(filename, limit)
            reads = reads + 1;
            check(limit <= 16 * 1024 * 1024, 'Every read has a finite bound');
            return files[filename], 'Fixture artwork absent.';
        end,
        upload = function(bytes, width, height)
            uploads = uploads + 1;
            equal(bytes:sub(1, 4), 'DDS ', 'Only validated DDS reaches upload');
            check(width <= 128 and height <= 128, 'Font atlas never reaches GPU');
            return { id = 0xF0000000 + uploads, release = function() released = released + 1; end };
        end,
        now = function() clocks = clocks + 1; return instant; end,
        device = function() device_reads = device_reads + 1; return current_device; end,
    };
    assets._set_platform_for_tests(api);
end
fixture();
equal(assets.texture('frame', 'newtex'), nil, 'Cold texture inspection stays empty');
check(assets.reason('xiview') ~= nil, 'Cold art has a readable reason');
equal(reads, 0, 'Draw-time inspection reads no files');
equal(assets.check_device(), false, 'First device establishes a baseline');
check(assets.prepare('frame'), 'Frame prepares');
equal(reads, 1, 'Frame reads only its own DAT');
equal(uploads, 4, 'Frame uploads four pieces');
equal(device_reads, 1, 'Prepare never rechecks the device');
check(assets.texture('frame', 'hfr1').across, 'Uniform horizontal edge can stretch');
check(assets.texture('frame', 'vfr1').down, 'Uniform vertical edge can stretch');
check(assets.texture('frame', 'newtex').id > 0x7FFFFFFF, 'Unsigned handles retain their high bit');
local before = clocks;
for _ = 1, 20 do check(assets.prepare('frame'), 'Ready frame stays ready'); end
equal(clocks, before, 'Ready preparation reads no clock');
equal(reads, 1, 'Ready preparation reads no files');
equal(uploads, 4, 'Ready preparation uploads nothing');
local raw, why = assets.font_pixels('original');
check(raw ~= nil and why == nil and raw.width == 1024 and raw.height == 64 and raw.format == 'DXT3', 'Font generator gets the cropped raw atlas');
equal(#raw.dds, 128 + 1024 * 64, 'Only the usable font rows are retained on CPU');
equal(uploads, 4, 'Font preparation requires no GPU');
check(assets.prepare('original'), 'Original gauge prepares');
equal(uploads, 5, 'Original preparation uploads only gauge');
check(assets.prepare('xiview'), 'Configured XI View prepares');
equal(uploads, 6, 'XI View preparation uploads only gauge');
equal(reads, 4, 'Only stock frame, stock atlas, overlay config and chosen atlas read');
check(assets.texture('xiview', 'gauge').id ~= assets.texture('original', 'gauge').id, 'Stock and replacement handles stay distinct');
equal(assets.reason('xiview', 'gauge'), nil, 'Loaded replacement has no failure reason');
equal(assets.texture('original', 'moji'), nil, 'Font is not uploaded');
current_device = 0;
equal(assets.check_device(), false, 'A temporarily missing device leaves the cache intact');
equal(released, 0, 'Missing device releases nothing');
current_device = 11;
check(assets.check_device(), 'Replacement device is detected');
equal(released, 6, 'Each old texture released exactly once');
equal(assets.texture('frame', 'newtex'), nil, 'Old handles are no longer exposed');
check(assets.prepare('frame'), 'Frame rebuilds on replacement device');
assets.clear();
equal(released, 10, 'New textures released on clear');
assets.clear();
equal(released, 10, 'Repeated clear is safe');

fixture();
local actual_upload = api.upload;
local attempts = 0;
api.upload = function(...)
    attempts = attempts + 1;
    if attempts == 2 then return nil, 'Device busy.'; end
    return actual_upload(...);
end;
equal(assets.prepare('frame'), false, 'Partial upload reports incomplete');
equal(assets.texture('frame', 'corner'), nil, 'Failed texture is absent');
check(assets.texture('frame', 'newtex') ~= nil, 'Successful sibling is retained');
equal(assets.reason('frame', 'corner'), 'Device busy.', 'Exact bounded failure reason remains');
for _ = 1, 20 do equal(assets.prepare('frame'), false, 'Retry waits'); end
equal(attempts, 4, 'Failures cannot retry every frame');
instant = 5;
check(assets.prepare('frame'), 'Retry recovers after deadline');
equal(attempts, 5, 'Retry uploads only missing sibling');
equal(reads, 1, 'Retry never rereads the DAT');
assets.clear();
equal(released, 4, 'Partial success plus recovered resource all released');

for _, invalid in ipairs({ -1, 0, 1.5, 0 / 0, math.huge, 0x100000000 }) do
    fixture();
    api.upload = function() return { id = invalid, release = function() released = released + 1; end }; end;
    equal(assets.prepare('original'), false, 'Invalid texture handle rejected');
    equal(assets.texture('original', 'gauge'), nil, 'Invalid handle cannot reach renderer');
    equal(released, 1, 'Rejected resource is released');
    assets.clear();
    equal(released, 1, 'Rejected resource is not released twice');
end

fixture();
files[game .. '/ROM/0/14.DAT'] = nil;
equal(assets.prepare('frame'), false, 'Missing source falls back');
before = clocks;
instant = 99;
equal(assets.prepare('frame'), false, 'Missing source stays cached until reload');
equal(reads, 1, 'Missing source is not reread every frame');
equal(clocks, before, 'Missing source does not read the retry clock');
check(assets.reason('frame', 'newtex') ~= nil, 'Missing source has readable reason');
fixture();
files[game .. '/ROM/119/51.DAT'] = texture('moji', 1024, 2048, 'DXT3');
equal(assets.prepare('original'), false, 'Missing gauge does not substitute font pixels');
before = clocks;
instant = 99;
equal(assets.prepare('original'), false, 'Missing selected texture stays unavailable');
equal(clocks, before, 'Permanent partial source is not retried');
check(assets.font_pixels('original') ~= nil, 'Valid font survives missing gauge');
fixture();
files[install .. '/config/pivot/pivot.ini'] = '[settings]\nroot_path=polplugins/DATs\n[overlays]\n0=XiView/../../Other\n';
equal(assets.prepare('xiview'), false, 'Parent path in overlay name is rejected');
equal(reads, 1, 'Invalid overlay never reads outside configured root');
fixture();
api.read = function() error('read denied'); end;
equal(assets.prepare('frame'), false, 'Read exceptions become fallback');
check(assets.reason('frame') ~= nil, 'Read exception gets readable reason');

fixture();
local rows = {};
for row = 0, 511 do rows[#rows + 1] = string.rep(string.char(row % 256), 4096); end
files[game .. '/ROM/119/51.DAT'] = texture('moji', 1024, 2048, 'DXT3', table.concat(rows)) .. texture('gauge', 64, 64);
local uploaded_font;
actual_upload = api.upload;
api.upload = function(bytes, width, height)
    if width ~= 1024 then return actual_upload(bytes, width, height); end
    uploads = uploads + 1;
    uploaded_font = bytes;
    equal(height, 64, 'Only printable font rows and filtering edges reach GPU');
    return { id = 0xF0000000 + uploads, release = function() released = released + 1; end };
end;
equal(assets.prepare_font('frame'), false, 'Frame cannot request a bitmap font');
equal(reads, 0, 'Invalid font selection never reads files');
assets.check_device();
local prior_generation = assets.generation();
check(assets.prepare_font('original'), 'Explicit bitmap request uploads original font');
equal(uploads, 1, 'Bitmap request does not upload a gauge');
equal(assets.texture('original', 'gauge'), nil, 'Gauge remains demand-loaded');
local picture = assets.texture('original', 'moji');
check(picture and picture.width == 1024 and picture.height == 64, 'Bitmap lookup has cropped texture dimensions');
equal(assets.reason('original', 'moji'), nil, 'Prepared bitmap clears its reason');
check(assets.generation() > prior_generation, 'Bitmap upload invalidates renderer caches');
equal(#uploaded_font, 128 + 1024 * 64, 'Cropped DDS byte size is exact');
equal(uploaded_font:sub(13, 16), le32(64), 'Cropped DDS reports correct height');
equal(uploaded_font:sub(21, 24), le32(1024 * 64), 'Cropped DDS reports correct compressed size');
raw = assets.font_pixels('original');
equal(raw.height, 64, 'Metrics share the cropped atlas with the uploaded texture');
equal(raw.dds, uploaded_font, 'Bitmap upload reuses the same cropped DDS without repacking');
equal(uploaded_font:sub(129, 128 + 4096 * 9), table.concat(rows, '', 1, 9), 'Top 36 source rows keep colors and alpha byte-for-byte');
equal(uploaded_font:sub(129 + 4096 * 9, 128 + 4096 * 15), string.rep('\0', 4096 * 6), 'Unused middle rows are transparent');
equal(uploaded_font:sub(-4096), rows[#rows], 'Original last block row preserves wrap-edge filtering');
equal(reads, 1, 'Font texture and metrics share one source read');
before = clocks;
for _ = 1, 20 do check(assets.prepare_font('original'), 'Ready bitmap stays ready'); end
equal(clocks, before, 'Ready bitmap preparation does not read the clock');
equal(uploads, 1, 'Ready bitmap preparation never uploads again');
check(assets.prepare('original'), 'Gauge can prepare after bitmap');
equal(uploads, 2, 'Gauge upload stays independent');
check(assets.prepare_font('xiview'), 'XI View bitmap prepares independently');
check(assets.texture('xiview', 'moji').id ~= picture.id, 'Original and replacement fonts retain distinct textures');
current_device = 11;
check(assets.check_device(), 'Device replacement includes bitmap textures');
equal(released, 3, 'Original font, gauge and replacement font released exactly once');
equal(assets.texture('original', 'moji'), nil, 'Old bitmap texture is never reused on new device');
check(assets.prepare_font('original'), 'Bitmap recovers on the replacement device');
assets.clear();
equal(released, 4, 'Rebuilt bitmap is also released');

fixture();
actual_upload = api.upload;
local font_attempts = 0;
api.upload = function(bytes, width, height)
    if width ~= 1024 then return actual_upload(bytes, width, height); end
    font_attempts = font_attempts + 1;
    if font_attempts == 1 then return nil, 'Font device busy.'; end
    uploads = uploads + 1;
    return { id = 0xF0000000 + uploads, release = function() released = released + 1; end };
end;
equal(assets.prepare_font('original'), false, 'Bitmap upload failure stays unavailable');
equal(assets.reason('original', 'moji'), 'Font device busy.', 'Bitmap upload failure is readable');
check(assets.prepare('original'), 'Font retry delay does not block the gauge');
for _ = 1, 20 do equal(assets.prepare_font('original'), false, 'Bitmap retry waits'); end
equal(font_attempts, 1, 'Bitmap failure cannot retry every frame');
instant = 5;
check(assets.prepare_font('original'), 'Bitmap retry recovers at its deadline');
equal(font_attempts, 2, 'Exactly one retry uploads the bitmap');
equal(reads, 1, 'Bitmap retries reuse original source pixels');
assets.clear();
equal(released, 2, 'Recovered bitmap and gauge released');

fixture();
api.upload = function(_, width)
    if width == 64 then return nil, 'Gauge device busy.'; end
    uploads = uploads + 1;
    return { id = 0xF0000000 + uploads, release = function() released = released + 1; end };
end;
equal(assets.prepare('original'), false, 'Gauge upload can fail independently');
check(assets.prepare_font('original'), 'Gauge retry delay does not block bitmap');
for _, invalid in ipairs({ -1, 0, 1.5, 0 / 0, math.huge, 0x100000000 }) do
    fixture();
    api.upload = function() return { id = invalid, release = function() released = released + 1; end }; end;
    equal(assets.prepare_font('original'), false, 'Invalid bitmap handle rejected');
    equal(assets.texture('original', 'moji'), nil, 'Invalid bitmap handle cannot reach renderer');
    equal(released, 1, 'Rejected bitmap resource released');
end
fixture();
files[game .. '/ROM/119/51.DAT'] = texture('gauge', 64, 64);
equal(assets.prepare_font('original'), false, 'Missing font cannot borrow gauge pixels');
check(assets.prepare('original'), 'Missing font leaves valid gauge usable');
before = clocks;
instant = 99;
equal(assets.prepare_font('original'), false, 'Missing font remains cached until reload');
equal(clocks, before, 'Missing font has no recurring retry work');
check(assets.reason('original', 'moji') ~= nil, 'Missing font reports its own reason');

assets.clear();
return { count = count };
