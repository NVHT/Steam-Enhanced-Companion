-- Run from this plugin's folder with any Lua: luajit test/theme.lua. No Steam, filesystem or network calls.
package.path = "backend/?.lua;" .. package.path
local themes = { activeTheme = "Steam-Enhanced", allowedScripts = true }
local requests = 0
local asked
package.loaded.millennium = { steam_path = function() return "." end }
-- Millennium's config: where it says (Linux keeps it out of Steam's folder), else in Steam's folder
local config, read
package.loaded.utils = {
    read_file = function(path) read = path return "{}" end,
    getenv = function(name) assert(name == "MILLENNIUM__CONFIG_PATH") return config end,
}
package.loaded.json = { decode = function() return { themes = themes } end }
package.preload.cjson = function() error("Millennium exposes cjson as json") end
package.loaded.logger = {}
package.loaded.http = { get = function(url)
    requests = requests + 1
    asked = url
    assert(url:match("^https://www%.steamgriddb%.com/api/v2/grids/steam/730%?"))
    return { status = 200, body = "results" }
end }
package.loaded.ffi = { os = "test" }
package.preload.bit = function() return {} end -- LuaJIT's; only the blur uses it
for folder, wanted in pairs({ [""] = "./millennium/config", ["/home/me/.config/millennium"] = "/home/me/.config/millennium" }) do
    config = folder ~= "" and folder or nil
    package.loaded.theme = nil
    require("theme")(true)
    assert(read == wanted .. "/config.json", read)
end
package.loaded.theme = nil
require("main")
local id, newer = string.rep("a", 36), string.rep("b", 36)
local function denied()
    for _, method in ipairs({Version, HasBackdrops, SetBlur, SetBlurUntitled, SetBlurSized, GetGuide,
        GetDiscussions, GetAchievementGroups, list_artwork, search_artwork_games, download_artwork,
        download_artwork_part, drop_artwork, save_artwork_file, save_local_artwork, SetCheckout}) do
        local ok, reason = pcall(method)
        assert(not ok and reason:find("Steam Enhanced is inactive", 1, true), tostring(reason))
    end
end
denied()
assert(ThemeWindow(id, true))
assert(list_artwork("test", "portrait", "steam", 730, 0, 3, 0) == "results")
assert(not pcall(download_artwork, "https://cdn.steamgriddb.com.example.org/file"))
assert(not pcall(save_artwork_file, 1, 1, "../", "png", ""))
assert(asked:find("&humor=false&nsfw=false&epilepsy=false", 1, true) and not asked:find("oneoftag", 1, true))
assert(asked:find("&dimensions=600x900,342x482,660x930", 1, true))
list_artwork("test", "portrait", "steam", 730, 0, 3, 1 + 4 + 8 + 16)
assert(asked:find("&humor=any&nsfw=false&epilepsy=any&oneoftag=humor,epilepsy", 1, true), asked)
assert(asked:find("&dimensions=512x512,1024x1024", 1, true), asked)
list_artwork("test", "portrait", "steam", 730, 0, 3, 8)
assert(not asked:find("oneoftag", 1, true))
assert(not pcall(list_artwork, "test", "portrait", "steam", 730, 0, 3, 32))
requests = 1 -- the rest counts the first alone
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
local status, written = 200, nil
package.loaded.http.get = function() error("http.get cuts binary bodies at a zero byte") end
package.loaded.http.download = function(src, path)
    assert(src == url)
    files[path] = body
    return { success = true, status = status, bytes_written = written or #body }
end
utils.base64_encode = function(bytes) return bytes end
local function refused()
    assert(not pcall(download_artwork, url))
    for path in pairs(files) do assert(not path:match("%.download$")) end
end
local webp_body = body
body = "\137PNG\r\n\26\n\0\0\0\13IHDR"
assert(download_artwork(url) == "png:" .. body)
body = "\0\0\1\0icon"
assert(download_artwork(url) == "ico:" .. body)
body = "\137PNG\r\n\26\n\0\0\0\13IHDR"
written = #body + 1 -- a short file
refused()
written = 11 * 1024 * 1024 + 1 -- more than one of Millennium's messages takes as base64
refused()
status, written = 404, nil
refused()
status, body = 200, webp_body
written = 16 * 1024 * 1024 + 1
assert(not pcall(save_local_artwork, 1, 730, "portrait", url))
written = nil
-- A download Steam closed on goes at the next start; nothing else in the folder does
files["left"], files["other"] = "x", "x"
package.loaded.fs.list = function(path)
    assert(path == "./millennium/")
    return {
        { name = ".artwork-browser-a.download", path = "left", is_file = true },
        { name = "config.download", path = "other", is_file = true },
    }
end
require("artwork").clear_downloads()
assert(not files["left"] and files["other"])
files["other"] = nil
package.loaded.fs.list = function() end
require("artwork").clear_downloads()
-- The Community and Steam Hunters answers keep their shape
local get, reply = package.loaded.http.get, nil
package.loaded.http.get = function() return reply end
package.loaded.logger.warn = function() end
reply = { status = 200, body = "page" }
assert(GetGuide("1", "english").html == "page" and GetAchievementGroups("730").json == "page")
reply = { status = 429 }
assert(GetGuide("1", "english").status == 429 and GetAchievementGroups("730").ok == false)
package.loaded.http.get = get
assert(save_local_artwork(1, 730, "portrait", url) == "/customimages/730_se_portrait.webp?v=test")
local webp = body
assert(files[base .. "portrait.webp"] == webp and files[target] == png)
assert(not pcall(save_local_artwork, 1, 730, "icon", url))
body = body:sub(1, -2)
assert(not pcall(save_local_artwork, 1, 730, "portrait", url))
body = "\137PNG\r\n\26\n\0\0\0\13IHDRsampleIEND\0\0\0\0"
assert(save_local_artwork(1, 730, "icon", url) == "/customimages/730_se_icon.png?v=test")
assert(files[base .. "icon.png"] == body and files[base .. "portrait.webp"] == webp)
local decode64 = utils.base64_decode
utils.base64_decode = function(text) return text == "aWNvbg==" and body or "image" end
files[base .. "icon.png"] = nil
assert(save_local_artwork(1, 730, "icon", "data:image/png;base64,aWNvbg==") == "/customimages/730_se_icon.png?v=test")
assert(files[base .. "icon.png"] == body)
assert(not pcall(save_local_artwork, 1, 730, "icon", "data:image/png;base64,aW1n"))
assert(not pcall(save_local_artwork, 1, 730, "portrait", "data:image/png;base64,aWNvbg=="))
files[base .. "portrait.webp"] = nil
utils.base64_decode = function(text) return text == "d2VicA==" and webp or "image" end
assert(save_local_artwork(1, 730, "portrait", "data:image/webp;base64,d2VicA==") == "/customimages/730_se_portrait.webp?v=test")
assert(files[base .. "portrait.webp"] == webp)
assert(not pcall(save_local_artwork, 1, 730, "portrait", "data:image/webp;base64,aW1n"))
assert(not pcall(save_local_artwork, 1, 730, "icon", "data:image/webp;base64,d2VicA=="))
utils.base64_decode = decode64
assert(not pcall(save_local_artwork, 1, 730, "../", url))
assert(not pcall(save_local_artwork, 1, 730, "icon", "https://invalid.example/icon.png"))
assert(not pcall(list_artwork, "test", "portrait", "steam", 730, 0, 2, 0))
-- Checkout: the options and palette in one stylesheet, which the theme's own imports
local sheet = "./millennium/themes/steam-enhanced-checkout.css"
local wanted
local decode = package.loaded.json.decode
package.loaded.json.decode = function(text) return text == "checkout" and wanted or decode(text) end
wanted = { files = { "options/appearance/corners-square.css" }, vars = { ["--se-bg"] = "#101010" } }
assert(SetCheckout("checkout"))
assert(files[sheet] == '@import url("Steam-Enhanced/options/appearance/corners-square.css");\n:root:root{--se-bg:#101010}')
wanted = { files = {}, vars = { ["--se-font"] = '"SN Pro", Arial' } }
assert(SetCheckout("checkout") and files[sheet] == ':root:root{--se-font:"SN Pro", Arial}')
wanted = { files = { "options/../../other.css" }, vars = {} }
assert(not pcall(SetCheckout, "checkout"))
wanted = { files = {}, vars = { ["--se-bg"] = "url(//example.org)", ["--se-font"] = "a;}b{", ["color"] = "#101010" } }
assert(SetCheckout("checkout") and not files[sheet])
wanted = { files = { "options/web/width-wide.css" }, vars = {} }
local write = utils.write_file
utils.write_file = function() return false end
assert(not pcall(SetCheckout, "checkout"))
utils.write_file = write
assert(SetCheckout("checkout") and files[sheet])
-- A theme that reads it from its own folder: moved there, and written again after an update took it away
local inside = "./millennium/themes/Steam-Enhanced/web/checkout/saved-theme-settings.css"
wanted.inside = true
for _ = 1, 2 do
    assert(SetCheckout("checkout") and not files[sheet])
    assert(files[inside] == '@import url("../../options/web/width-wide.css");')
    files[inside] = nil
end
assert(SetCheckout("checkout"))
require("checkout").clear() -- as the plugin unloads
assert(not files[inside])
package.loaded.json.decode = decode
assert(ThemeWindow(newer, true))
ThemeWindow(id, false)
assert(HasBackdrops() == false and Version() == "" and SetBlur("Steam", true, "acrylic") == 0) -- no blur off Windows
ThemeWindow(newer, false)
denied()
assert(ThemeWindow(id, true))
-- A call between a theme switch and the reload leaves the closing window its cleanup
local blur, clears = require("window_blur"), 0
local clear_all = blur.clear_all
blur.clear_all = function() clears = clears + 1 end
themes.activeTheme = "Steam-Enhanced-fake"
denied()
ThemeWindow(id, false)
assert(clears == 1)
blur.clear_all = clear_all
assert(not pcall(ThemeWindow, id, true))
themes.activeTheme = "Steam-Enhanced-Vite-Dev"
assert(ThemeWindow(id, true))
themes.allowedScripts = false
denied()
assert(requests == 1)
print("Companion activation and artwork checks passed")
