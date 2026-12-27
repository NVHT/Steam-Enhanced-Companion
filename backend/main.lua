--[[
Steam Enhanced Companion: what the theme can't do from a page. The theme calls the global functions
these files define (---@ffi) through its plugin bridge (client/shared/plugin-rpc.js):
- window_blur.lua: acrylic or Mica behind Steam's windows (SetBlur, SetBlurUntitled, SetBlurSized,
  HasBackdrops, Version); on Linux KDE Plasma's and Hyprland's blur (x11_blur.lua)
- main_window.lua: Steam's main window made see-through on Linux, for that blur
- guides.lua: a Community guide's page for the overlay (GetGuide)
- discussions.lua: a game's Community discussions for the overlay (GetDiscussions)
- community.lua: the Community page fetch the two above share
- steamhunters.lua: a game's achievement groups by base game and DLC (GetAchievementGroups)
- artwork.lua: SteamGridDB's artwork, searched, downloaded and saved (search_artwork_games, list_artwork,
  download_artwork, download_artwork_part, drop_artwork, save_artwork_file, save_local_artwork)
- checkout.lua: the theme's settings on Steam's checkout, which runs no theme script (SetCheckout)
- first_frame.lua: Steam's main and sign-in windows in the theme's colour before Millennium adds the theme
- splash.lua, splash_art.lua: Steam's own splash in the theme's look, its files swapped and put back
- theme.lua: whether Steam Enhanced is the active theme (ThemeWindow), asked by every call above
- settings.lua: Millennium's own settings, for theme.lua and splash.lua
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
local splash = require("splash")

local function on_load()
    logger:info("Loaded")
    artwork.clear_downloads()
    millennium.ready()
    splash() -- after ready: Steam's start waits for that
end

-- Not called when Steam crashes or is killed: Windows drops the blur with the windows then
local function on_unload()
    window_blur.clear_all()
    checkout.clear()
    splash()
end

local patches = require("first_frame")
for _, patch in ipairs(require("main_window")) do patches[#patches + 1] = patch end

return { patches = patches, on_load = on_load, on_unload = on_unload, on_frontend_loaded = function() end }
