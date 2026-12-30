-- Millennium can keep the backend loaded across theme changes.
local names = { ["Steam-Enhanced"] = true, ["Steam-Enhanced-Vite"] = true, ["Steam-Enhanced-Vite-Dev"] = true }
local settings = require("core.settings")
local M = {}

local current

-- A background check must never prevent another feature from answering its caller.
local function activity(config)
    if M.on_activity then pcall(M.on_activity, config) end
end

-- Startup runs before a window registers. Splash already read this call's settings to check the plugin.
function M.active(starting, config)
    local notify = not starting and not config
    config = config or settings()
    local theme = config.themes
    if not theme or theme.allowedScripts ~= true or not names[theme.activeTheme] or not (starting or current) then
        current = nil
        error("Steam Enhanced is inactive.")
    end
    if notify then activity(config) end
    return theme.activeTheme
end

function M.connected(id)
    M.active(false, settings())
    return current == id
end

function M.window(id, active, on_close)
    if active then
        local config = settings()
        M.active(true, config)
        if type(id) ~= "string" or #id ~= 36 then return false end
        current = id
        activity(config)
    -- A call after a theme switch has forgotten the window already: its blur still goes
    elseif not current or current == id then
        current = nil
        on_close()
    end
    return current == id
end

return M
