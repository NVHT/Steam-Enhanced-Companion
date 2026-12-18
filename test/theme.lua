-- Run from this plugin's folder with LuaJIT. No Steam, filesystem or network calls.
package.path = "backend/?.lua;" .. package.path
local themes = { activeTheme = "Steam-Enhanced", allowedScripts = true }
local requests = 0
package.loaded.millennium = { steam_path = function() return "." end }
package.loaded.utils = { read_file = function() return "{}" end }
package.loaded.json = { decode = function() return { themes = themes } end }
package.preload.cjson = function() error("Millennium exposes cjson as json") end
package.loaded.logger = {}
package.loaded.http = { get = function(url)
    requests = requests + 1
    assert(url:match("^https://www%.steamgriddb%.com/api/v2/grids/steam/730%?"))
    return { status = 200, body = "results" }
end }
package.loaded.ffi = { os = "test" }
require("main")
local id, newer = string.rep("a", 36), string.rep("b", 36)
local function denied()
    for _, method in ipairs({Version, HasBackdrops, SetBlur, SetBlurUntitled, GetGuide,
        GetDiscussions, GetAchievementGroups, list_artwork, search_artwork_games, download_artwork,
        save_artwork_file, save_local_artwork}) do
        local ok, reason = pcall(method)
        assert(not ok and reason:find("Steam Enhanced is inactive", 1, true), tostring(reason))
    end
end
denied()
assert(ThemeWindow(id, true))
assert(list_artwork("test", "portrait", "steam", 730, 0, 3, 0) == "results")
assert(not pcall(download_artwork, "https://cdn.steamgriddb.com.example.org/file"))
assert(not pcall(save_artwork_file, 1, 1, "../", "png", ""))
local files = {}
local target = "./userdata/1/config/grid/730p.png"
local alternate = "./userdata/1/config/grid/730p.jpg"
local png = "\137PNG\r\n\26\nimage"
files[target], files[alternate] = "previous", "other"
local fail = true
package.loaded.fs = {
    is_symlink = function() return false end,
    is_directory = function() return true end,
    exists = function(path) return files[path] ~= nil end,
    is_file = function(path) return files[path] ~= nil end,
    remove = function(path) files[path] = nil end,
    rename = function(from, to)
        if fail and from:match("%.pending$") then return false end
        files[to], files[from] = files[from], nil
        return true
    end,
}
local utils = package.loaded.utils
utils.base64_decode = function() return png end
utils.uuid = function() return "test" end
utils.read_file = function(path) return files[path] or "{}" end
utils.write_file = function(path, bytes) files[path] = bytes return true end
assert(not pcall(save_artwork_file, 1, 730, "portrait", "png", "image"))
assert(files[target] == "previous" and files[alternate] == "other")
fail = false
assert(save_artwork_file(1, 730, "portrait", "png", "image"))
assert(files[target] == png and not files[alternate])
for path in pairs(files) do assert(path == target) end
local base = "./userdata/1/config/grid/730_se_"
local url = "https://cdn2.steamgriddb.com/sample.webp"
local body = "RIFF\16\0\0\0WEBPVP8XANIMANMF"
package.loaded.http.get = function(src)
    assert(src == url)
    return { status = 200, body = body }
end
assert(save_local_artwork(1, 730, "portrait", url) == "/customimages/730_se_portrait.webp?v=test")
local webp = body
assert(files[base .. "portrait.webp"] == webp and files[target] == png)
assert(not pcall(save_local_artwork, 1, 730, "icon", url))
body = body:sub(1, -2)
assert(not pcall(save_local_artwork, 1, 730, "portrait", url))
body = "\137PNG\r\n\26\n\0\0\0\13IHDRsampleIEND\0\0\0\0"
assert(save_local_artwork(1, 730, "icon", url) == "/customimages/730_se_icon.png?v=test")
assert(files[base .. "icon.png"] == body and files[base .. "portrait.webp"] == webp)
assert(not pcall(save_local_artwork, 1, 730, "../", url))
assert(not pcall(save_local_artwork, 1, 730, "icon", "https://invalid.example/icon.png"))
assert(ThemeWindow(newer, true))
ThemeWindow(id, false)
assert(HasBackdrops() == false)
ThemeWindow(newer, false)
denied()
assert(ThemeWindow(id, true))
themes.activeTheme = "Steam-Enhanced-fake"
denied()
assert(not pcall(ThemeWindow, id, true))
themes.activeTheme = "Steam-Enhanced-Vite-Dev"
assert(ThemeWindow(id, true))
themes.allowedScripts = false
denied()
assert(requests == 1)
print("Companion activation and artwork checks passed")
