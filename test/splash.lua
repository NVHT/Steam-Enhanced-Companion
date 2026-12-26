-- Steam's splash files, themed and put back (backend/splash.lua), on files kept in memory. Run from the
-- plugin's folder with any Lua: luajit test/splash.lua
package.path = "backend/?.lua;" .. package.path
local files, locked, warned = {}, nil, 0
local enabled, active = { "steam-enhanced-companion" }, true
package.loaded.millennium = { steam_path = function() return "." end }
package.loaded.json = { decode = function(text) return assert(text) and { plugins = { enabledPlugins = enabled } } end }
package.loaded.theme = function() assert(active) end
package.loaded.logger = { warn = function() warned = warned + 1 end }
package.loaded.splash_art = { ["splash_bg.jpg"] = "themed", ["steam_spinner_no_scale.png"] = "ring" }
package.loaded.utils = {
    read_file = function(path) return files[path] end,
    write_file = function(path, bytes) files[path] = bytes return true end,
    base64_decode = function(text) return text end,
    getenv = function() return "/home/me/.config/millennium" end, -- as on Linux; test/theme.lua has both places
}
package.loaded.fs = {
    create_directories = function() end,
    remove = function(path) files[path] = nil end,
    rename = function(from, to)
        if to == locked then return false end
        files[to], files[from] = files[from], nil
        return true
    end,
}
local update = require("splash")
local config = "/home/me/.config/millennium/config.json"
local picture, spinner = "./resource/splash_bg.jpg", "./resource/steam_spinner_no_scale.png"
local saved = "./millennium/steam-enhanced-splash/"
local first, second = ("a"):rep(200), ("b"):rep(300)
local function themed(path, size) return #files[path] == size and files[path]:find("^%l+%z+Steam Enhanced") ~= nil end
local function clean() for path in pairs(files) do assert(not path:find("%.se%-new$"), path) end end

files[picture], files[spinner] = first, second
update() -- no config to read: nothing is touched
assert(files[picture] == first)
files[config] = "{}"

-- Steam holds the spinner open, then lets go; an exit with the plugin on keeps the themed files
locked = spinner
update()
assert(themed(picture, 200) and files[spinner] == second and files[saved .. "steam_spinner_no_scale.png"] == second)
clean()
locked = nil
update()
update()
assert(themed(spinner, 300) and files[saved .. "splash_bg.jpg"] == first)

-- A Steam update brings a new original of another size
local newer = ("c"):rep(250)
files[picture] = newer
update()
assert(themed(picture, 250) and files[saved .. "splash_bg.jpg"] == newer)

-- An older companion's art is replaced, never backed up as Steam's
files[picture] = files[picture]:gsub("%d%d%d$", "000")
update()
assert(not files[picture]:find("000$") and files[saved .. "splash_bg.jpg"] == newer)

-- Turned off, or another theme: Steam's own again
enabled = {}
update()
assert(files[picture] == newer and files[spinner] == second and not files[saved .. "splash_bg.jpg"])
enabled = { "steam-enhanced-companion" }
update()
assert(themed(picture, 250))
active = false
files[spinner] = first -- Steam replaced this one meanwhile
update()
assert(files[picture] == newer and files[spinner] == first and not files[saved .. "steam_spinner_no_scale.png"])

-- No room for the themed file: Steam's stays
active, files[picture] = true, "tiny"
update()
assert(files[picture] == "tiny" and warned == 1)
clean()
print("Splash checks passed")
