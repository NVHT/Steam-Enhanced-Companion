-- The first frame's patches (backend/first_frame.lua): the theme they start from, and what the added code does
-- in Steam's own. Run from the plugin's folder: luajit test/first_frame.lua, then node test/first_frame.mjs,
-- which runs the added code in the installed Steam's own.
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
-- Always patched, so that a theme picked later has its cover; only the fallback follows the theme
for _, case in ipairs({
    { nil, "0" },
    { { activeTheme = "default", allowedScripts = true }, "0" },
    { { activeTheme = "Steam-Enhanced", allowedScripts = false }, "0" },
    { { activeTheme = "Steam-Enhanced", allowedScripts = true }, "1" },
}) do
    local list = patches(case[1])
    assert(#list == 2)
    for _, patch in ipairs(list) do
        assert(patch.transforms[1].replace:find('"se-first-frame")??"' .. case[2] .. '"', 1, true))
    end
end

local list = patches({ activeTheme = "Steam-Enhanced", allowedScripts = true })
-- Quotes that would end the script's own string; Millennium then drops every plugin's patches to the file
local styles = 0
for style in list[1].transforms[1].replace:gmatch('return"(<style>.-</style>)"') do
    styles = styles + 1
    assert(not style:find('["`\\$]'))
end
assert(styles == 2)
-- \1if is a group named "1if" to Millennium, not group 1: empty, and the file's syntax breaks
for _, patch in ipairs(list) do assert(not patch.transforms[1].replace:find("\\%d[%w_]")) end
if arg[1] == "print" then
    for _, patch in ipairs(list) do
        io.write(patch.find, "\0", patch.transforms[1].match, "\0", patch.transforms[1].replace, "\0")
    end
else
    print("first frame passed")
end
