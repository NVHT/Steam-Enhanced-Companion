-- Steam's checkout in the theme's settings. Millennium runs no script on that page, so the theme can't
-- add its options there itself: they go in a stylesheet its web/checkout/page.css imports. Not linked
-- from here (add_browser_css): Millennium drops a plugin's links whenever its own config changes.
local active_theme = require("core.theme").active
local themes = require("millennium").steam_path() .. "/millennium/themes/"
local outside = themes .. "steam-enhanced-checkout.css" -- where Steam Enhanced 1.10.3 and older read it
local path = outside

local function clear()
    require("fs").remove(path)
end

-- The checks of the theme's own core/core.js: a colour, or a list of font names
local function safe(token, value)
    if type(token) ~= "string" or type(value) ~= "string" or #value > 512 or not token:match("^%-%-se%-[a-z0-9%-]+$") then
        return false
    end
    if token == "--se-font" then
        return value:match('^[%w_ .,"\128-\255%-]+$') ~= nil and select(2, value:gsub('"', "")) % 2 == 0
    end
    return value:match("^#%x%x%x%x%x%x$") ~= nil or value:match("^rgba%([%d ,.]+%)$") ~= nil
end

---@ffi
---@param settings string
---@return boolean
function SetCheckout(settings)
    local theme = active_theme()
    if type(settings) ~= "string" or #settings > 16384 then error("Invalid checkout settings.") end
    local wanted = require("json").decode(settings)
    local folder = wanted.inside and "../../" or theme .. "/"
    local css = {}
    for _, file in ipairs(wanted.files) do
        if type(file) ~= "string" or not file:match("^options/[a-z%-]+/[a-z0-9%-]+%.css$") then
            error("Invalid checkout settings.")
        end
        css[#css + 1] = '@import url("' .. folder .. file .. '");'
    end
    for token, value in pairs(wanted.vars) do
        if safe(token, value) then css[#css + 1] = ":root:root{" .. token .. ":" .. value .. "}" end
    end
    local target = wanted.inside and themes .. theme .. "/web/checkout/saved-theme-settings.css" or outside
    if target ~= path then
        clear()
        path = target
    end
    if #css == 0 then
        clear()
    elseif not require("utils").write_file(path, table.concat(css, "\n")) then
        error("Could not write checkout settings.")
    end
    return true
end

return { clear = clear }
