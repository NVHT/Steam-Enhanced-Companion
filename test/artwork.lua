-- Run from this plugin's folder with any Lua: luajit test/artwork.lua. No Steam, filesystem or network calls.
package.path = "backend/?.lua;" .. package.path
local MB = 1024 * 1024
local files, picture, fail = {}, "", nil
local ids, longest = 0, 0
package.loaded.theme = function() end
package.loaded.millennium = { steam_path = function() return "." end }
package.loaded.http = { download = function(_, path, options)
    assert(options.timeout <= 20)
    if fail then return nil, "Timeout was reached" end
    local from, to = (options.headers and options.headers.Range or ""):match("^bytes=(%d+)%-(%d+)$")
    local body, status = picture, 200
    if from then
        body, status = picture:sub(from + 1, to + 1), 206
        if body == "" then body, status = "no such range", 416 end
    end
    files[path] = body
    longest = math.max(longest, #body)
    return { status = status, bytes_written = #body }
end }
package.loaded.fs = {
    remove = function(path) files[path] = nil end,
    rename = function(from, to) files[to], files[from] = files[from], nil return true end,
    exists = function(path) return files[path] ~= nil end, is_file = function(path) return files[path] ~= nil end,
    is_symlink = function() return false end, is_directory = function() return true end,
}
package.loaded.utils = {
    uuid = function() ids = ids + 1 return "id" .. ids end,
    read_file = function(path) return files[path] end,
    write_file = function(path, bytes) files[path] = bytes return true end,
    append_file = function(path, bytes) files[path] = (files[path] or "") .. bytes return true end,
    base64_encode = function(bytes) return bytes end,
    base64_decode = function(text) return text end,
}
require("artwork")
local url = "https://cdn2.steamgriddb.com/hero/a.png"
local grid = "./userdata/1/config/grid/"

local function png(size) return "\137PNG\r\n\26\n" .. ("x"):rep(size - 8) end
local function webp(size)
    local n = size - 8
    return "RIFF" .. string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216))
        .. "WEBPVP8X" .. ("x"):rep(size - 16)
end
local function gather(send)
    local from, parts = 0, {}
    repeat
        local next, bytes = download_artwork_part(url, from, send):match("^(%d+):(.*)$")
        parts[#parts + 1] = bytes
        from = tonumber(next)
    until from == 0
    return table.concat(parts)
end
local function nothing_left()
    for path in pairs(files) do assert(not path:match("%.download$"), path) end
end

-- A picture of any size comes in short parts, also when its last one is full
local part = MB - 1
for _, size in ipairs({ 100, part, 3 * part, 20 * MB + 5 }) do
    picture, longest = png(size), 0
    assert(gather(true) == picture)
    assert(longest <= part)
    assert(save_artwork_file(1, 70, "hero", "png", url))
    assert(files[grid .. "70_hero.png"] == picture)
    drop_artwork(url)
    nothing_left()
end
picture = webp(45 * MB)
assert(gather(false) == "")
assert(save_local_artwork(1, 70, "hero", url):match("^/customimages/70_se_hero%.webp"))
assert(files[grid .. "70_se_hero.webp"] == picture)
drop_artwork(url)
nothing_left()

-- A part that fails is asked for again from where it was
picture = png(2 * part + 9)
local from = tonumber(download_artwork_part(url, 0, true):match("^%d+"))
assert(from == part)
fail = true
local ok, problem = pcall(download_artwork_part, url, from, true)
assert(not ok and problem:match("Artwork download failed: Timeout was reached"), problem)
fail = false
assert(download_artwork_part(url, from, true):match("^(%d+):") == tostring(2 * part))
assert(not pcall(download_artwork_part, url, 5, true)) -- not where it is
assert(not pcall(save_artwork_file, 1, 70, "hero", "png", url)) -- not all of it yet
assert(download_artwork_part(url, 2 * part, true):match("^0:"))
drop_artwork(url)
assert(not pcall(download_artwork_part, "https://example.org/a.png", 0, true))

-- In one go, for older themes: no more than fits in a message
picture = png(9 * MB)
assert(#download_artwork(url) == 9 * MB + 4)
picture = png(11 * MB + 1)
ok, problem = pcall(download_artwork, url)
assert(not ok and problem:match("Artwork is too large"), problem)
nothing_left()
print("artwork: passed")
