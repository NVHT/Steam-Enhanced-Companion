-- Run from this plugin's folder with any Lua: luajit test/artwork.lua. No Steam, filesystem or network calls.
package.path = "backend/?.lua;" .. package.path
local MB = 1024 * 1024
local size, written = 0, nil
local function picture() return "\137PNG\r\n\26\n" .. ("x"):rep(size - 8) end
package.loaded.theme = function() end
package.loaded.millennium = { steam_path = function() return "." end }
package.loaded.http = { download = function() return { status = 200, bytes_written = size } end }
package.loaded.fs = {
    remove = function() end, rename = function() return true end, exists = function() return false end,
    is_symlink = function() return false end, is_directory = function() return true end,
}
package.loaded.utils = {
    uuid = function() return "id" end,
    read_file = function(path) return path:match("%.pending$") and written or picture() end,
    write_file = function(_, bytes) written = bytes return true end,
    base64_encode = function(bytes) return bytes end,
    base64_decode = picture, -- the request's own length is checked on the real base64
}
require("artwork")
local url = "https://cdn2.steamgriddb.com/hero/a.png"

-- A 3840 x 1240 hero, larger than the 4 MiB the limit once was, and one at the limit
for _, bytes in ipairs({ 9 * MB, 16 * MB }) do
    size = bytes
    assert(#download_artwork(url) == size + 4)
    assert(save_artwork_file(1, 70, "hero", "png", ("A"):rep(4 * math.ceil(size / 3))))
    assert(#written == size)
end
size = 16 * MB + 1
local ok, problem = pcall(download_artwork, url)
assert(not ok and problem:match("Artwork is too large"), problem)
-- Icons stay small
size = 4 * MB + 1
ok, problem = pcall(save_local_artwork, 1, 70, "icon", url)
assert(not ok and problem:match("Artwork is too large"), problem)
print("artwork: passed")
