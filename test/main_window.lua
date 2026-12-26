-- The main window is patched see-through on Linux alone, and only for Steam Enhanced (backend/main_window.lua).
-- Run from the plugin's folder with any Lua: luajit test/main_window.lua
package.path = "backend/?.lua;" .. package.path
local active = true
package.loaded.theme = function() assert(active) end

local function patches(os, on)
    active = on
    package.loaded.ffi, package.loaded.main_window = { os = os }, nil
    return require("main_window")
end
assert(#patches("Windows", true) == 0 and #patches("Linux", false) == 0)
local replace = patches("Linux", true)[1].transforms[1].replace
-- A patch that breaks the file's syntax drops every plugin's patches to it
for _, pair in ipairs({ "()", "{}", "[]" }) do
    local depth = 0
    for at in replace:gmatch("[%" .. pair:sub(1, 1) .. "%" .. pair:sub(2) .. "]") do
        depth = depth + (at == pair:sub(1, 1) and 1 or -1)
        assert(depth >= 0)
    end
    assert(depth == 0, pair)
end
-- Linux draws a window over black without TransparentParentWindow
assert(replace:find("\\2|\\3.TransparentParentWindow", 1, true))
print("Main window checks passed")
