-- The first frame is patched in only for Steam Enhanced (backend/first_frame.lua). Run from the plugin's
-- folder with any Lua: luajit test/first_frame.lua
package.path = "backend/?.lua;" .. package.path
local themes
package.loaded.millennium = { steam_path = function() return "." end }
package.loaded.utils = { read_file = function() return "{}" end, getenv = function() end }
package.loaded.json = { decode = function() return { themes = themes } end }

local function patches(active)
    themes = active
    package.loaded.theme, package.loaded.first_frame = nil, nil
    return require("first_frame")
end
assert(#patches(nil) == 0)
assert(#patches({ activeTheme = "default", allowedScripts = true }) == 0)
assert(#patches({ activeTheme = "Steam-Enhanced", allowedScripts = false }) == 0)

local patch = patches({ activeTheme = "Steam-Enhanced", allowedScripts = true })[1]
local replace = patch.transforms[1].replace
-- Quotes that would end the script's own string; Millennium then drops every plugin's patches to the file
local styles = 0
for style in replace:gmatch('%?"(<style>.-</style>)":') do
    styles = styles + 1
    assert(not style:find('["`\\$]'))
end
assert(styles == 2)
print("first frame passed")
