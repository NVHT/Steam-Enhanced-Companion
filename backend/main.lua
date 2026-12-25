--[[
Steam Enhanced Companion: what the theme can't do from a page. The theme calls the global functions
these files define (---@ffi) through its plugin bridge (client/shared/plugin-rpc.js):
- window_blur.lua: acrylic or Mica behind Steam's windows (SetBlur, SetBlurUntitled, SetBlurSized,
  HasBackdrops, Version)
- guides.lua: a Community guide's page for the overlay (GetGuide)
- discussions.lua: a game's Community discussions for the overlay (GetDiscussions)
- community.lua: the Community page fetch the two above share
- steamhunters.lua: a game's achievement groups by base game and DLC (GetAchievementGroups)
- artwork.lua: SteamGridDB's artwork, searched, downloaded and saved (search_artwork_games, list_artwork,
  download_artwork, save_artwork_file, save_local_artwork)
- checkout.lua: the theme's settings on Steam's checkout, which runs no theme script (SetCheckout)
- theme.lua: whether Steam Enhanced is the active theme (ThemeWindow), asked by every call above
- web.lua: the request and the address encoding these share
]]
local logger = require("logger")
local millennium = require("millennium")

local window_blur = require("window_blur")
require("theme")
require("guides")
require("discussions")
require("steamhunters")
local artwork = require("artwork")
local checkout = require("checkout")

local function on_load()
    logger:info("Loaded")
    artwork.clear_downloads()
    millennium.ready()
end

-- Not called when Steam crashes or is killed: Windows drops the blur with the windows then
local function on_unload()
    window_blur.clear_all()
    checkout.clear()
end

return { on_load = on_load, on_unload = on_unload, on_frontend_loaded = function() end }
