--[[
Steam's splash in the theme's look. Steam draws it itself, before any plugin or theme loads, from two files
in its resource folder: so the themed ones (splash_art.lua) replace those, for the next start.

- The originals are kept in millennium/steam-enhanced-splash, and go back when the plugin is turned off or
  another theme is picked. Deleting the plugin while it is on leaves the themed ones until Steam updates.
- Steam checks its files by size at every start, so a themed file is filled up to the original's. The end
  of the filling (MARK) tells ours from Steam's: a Steam update that brings a new original is backed up anew.
]]
local root = require("millennium").steam_path()
local folder, backup = root .. "/resource/", root .. "/millennium/steam-enhanced-splash/"
local names = { "splash_bg.jpg", "steam_spinner_no_scale.png" }
local MARK = "Steam Enhanced Companion splash "
local VERSION = "003" -- three digits; raised with the art, so a newer picture replaces an older one

-- Written beside the target, then moved over it: Steam never finds half a file
local function put(path, bytes)
    local fs, utils = require("fs"), require("utils")
    local pending = path .. ".se-new"
    if utils.write_file(pending, bytes) and utils.read_file(pending) == bytes and fs.rename(pending, path) then
        return true
    end
    fs.remove(pending)
    return false
end

local function ours(bytes)
    return bytes:sub(-#MARK - #VERSION, -#VERSION - 1) == MARK
end

local function theme_file(name)
    local utils = require("utils")
    local current = utils.read_file(folder .. name)
    if not current or current:sub(-#MARK - #VERSION) == MARK .. VERSION then return end
    local art = utils.base64_decode(require("splash_art")[name])
    local space = #current - #art - #MARK - #VERSION
    if space < 0 then error(name .. " is smaller than the themed one") end
    if not ours(current) then
        require("fs").create_directories(backup)
        if not put(backup .. name, current) then error("could not back up " .. name) end
    end
    -- Steam can hold the spinner open while it starts: the next call, as it closes, gets it
    put(folder .. name, art .. ("\0"):rep(space) .. MARK .. VERSION)
end

local function restore_file(name)
    local fs, utils = require("fs"), require("utils")
    local current, original = utils.read_file(folder .. name), utils.read_file(backup .. name)
    if not original then return end
    -- Not ours any more: Steam has put its own back, and the backup is out of date
    if current and ours(current) and not put(folder .. name, original) then return end
    fs.remove(backup .. name)
end

local function wanted()
    for _, id in ipairs(require("settings")().plugins.enabledPlugins) do
        if id == "steam-enhanced-companion" then return (pcall(require("theme"), true)) end
    end
    return false
end

-- As the plugin loads and unloads. Millennium unloads it at every exit too, so that alone restores nothing
return function()
    local known, on = pcall(wanted)
    if not known then return end
    for _, name in ipairs(names) do
        local ok, reason = pcall(on and theme_file or restore_file, name)
        if not ok then require("logger"):warn("Splash: " .. tostring(reason)) end
    end
end
