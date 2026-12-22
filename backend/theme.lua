-- Millennium can keep the backend loaded across theme changes.
local config = require("millennium").steam_path() .. "/millennium/config/config.json"
local names = { ["Steam-Enhanced"] = true, ["Steam-Enhanced-Vite"] = true, ["Steam-Enhanced-Vite-Dev"] = true }

local current
local function check()
    local contents = require("utils").read_file(config)
    local settings = require("json").decode(contents)
    local theme = settings.themes
    if not theme or theme.allowedScripts ~= true or not names[theme.activeTheme] then
        current = nil
        error("Steam Enhanced is inactive.")
    end
    return theme.activeTheme
end

---@ffi
---@param id string
---@param active boolean
---@return boolean
function ThemeWindow(id, active)
    if active then
        check()
        if type(id) ~= "string" or #id ~= 36 then return false end
        current = id
    -- A call after a theme switch has forgotten the window already: its blur still goes
    elseif not current or current == id then
        current = nil
        require("window_blur").clear_all()
    end
    return current == id
end

-- Returns the active theme's folder name
return function()
    local name = check()
    if not current then error("Steam Enhanced is inactive.") end
    return name
end
