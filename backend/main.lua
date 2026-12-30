-- The theme calls the global functions marked ---@ffi through client/shared/plugin-rpc.js.
local logger = require("logger")
local millennium = require("millennium")
local theme = require("core.theme")
local blur = require("blur.api")
local downloads = require("artwork.downloads")
local checkout = require("web.checkout")
local splash = require("startup.splash")

require("artwork.catalog")
require("artwork.storage")
require("web.steamhunters")
theme.on_activity = require("updates.api")

---@ffi
---@param id string
---@param active boolean
---@return boolean
function ThemeWindow(id, active)
    return theme.window(id, active, blur.clear_all)
end

local function on_load()
    logger:info("Loaded")
    downloads.clear_downloads()
    millennium.ready()
    splash() -- Steam waits for ready before continuing startup.
end

local function on_unload()
    blur.clear_all()
    checkout.clear()
    splash()
end

-- Millennium reads the combined list once when loading the plugin.
local patches = {}
local function add_patches(group)
    for _, patch in ipairs(group) do patches[#patches + 1] = patch end
end
add_patches(require("startup.first_frame"))
add_patches(require("startup.main_window"))

return { patches = patches, on_load = on_load, on_unload = on_unload, on_frontend_loaded = function() end }
