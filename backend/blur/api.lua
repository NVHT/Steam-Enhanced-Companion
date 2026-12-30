-- The theme calls these globals through client/shared/plugin-rpc.js. Only load native bindings
-- for this desktop. Unsupported systems still expose the same calls.
local active_theme = require("core.theme").active
local os = require("ffi").os
local windows = os == "Windows" and require("blur.windows")
local x11 = os == "Linux" and require("blur.x11")
local platform = windows or x11 or { apply = function() return 0 end, clear_all = function() end }
local SIZE_SLACK = 3 -- px: the page rounds its size to CSS pixels

---@ffi
--- Whether the plugin is here and can blur; its version is millennium.toml's
---@return string
function Version()
    active_theme()
    return (windows or x11 and x11.available()) and "1" or ""
end

---@ffi
--- Whether Windows draws its own backdrops (Windows 11 22H2+): its acrylic brings its own tint, the
--- older one on Windows 10 none
---@return boolean
function HasBackdrops()
    active_theme()
    return windows and windows.has_backdrops or false
end

---@ffi
--- Whether "translucent" works on a Linux desktop that may have no blur (Windows always has it, as Version)
---@return boolean
function CanSeeThrough()
    active_theme()
    return x11 and x11.available(true) or false
end

---@ffi
--- Blurs, or clears, every Steam window with this exact title; how many it changed. Material:
--- "acrylic" (also when left out), "mica" or "translucent"
---@param title string
---@param on boolean
---@param material string
---@return number
function SetBlur(title, on, material)
    active_theme()
    if type(title) ~= "string" or title == "" then return 0 end
    return platform.apply(title, on, material)
end

---@ffi
--- As SetBlur, for every untitled Steam window: Windows gets no title for a context menu's, and
--- its page can't say where it is (Steam places it, unseen by the page). Hidden ones too: Steam
--- makes a menu's window once, hidden, and shows it again for each menu
---@param on boolean
---@param material string
---@return number
function SetBlurUntitled(on, material)
    active_theme()
    return platform.apply("", on, material)
end

---@ffi
--- As SetBlur, for the untitled Steam window on screen whose content is this size, in screen pixels:
--- the theme's chat window over a web page, which has no title either (Steam makes it as a menu's)
---@param width number
---@param height number
---@param on boolean
---@param material string
---@return number
function SetBlurSized(width, height, on, material)
    active_theme()
    if type(width) ~= "number" or type(height) ~= "number" then return 0 end
    return platform.apply("", on, material, function(w, h)
        return math.abs(w - width) <= SIZE_SLACK and math.abs(h - height) <= SIZE_SLACK
    end)
end

---@ffi
--- For a blurred window about to open a menu, which takes its focus and so its active mark: Windows then
--- fades its backdrop to flat grey until the theme asks again, a flash. Marks it active again within a
--- millisecond or two of losing the mark; whether it was lost before the timeout
---@param title string
---@return boolean
function KeepActive(title)
    active_theme()
    if not windows or not windows.has_backdrops or type(title) ~= "string" or title == "" then return false end
    return windows.keep_active(title)
end

return { clear_all = platform.clear_all }
