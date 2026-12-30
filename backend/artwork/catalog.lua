local active_theme = require("core.theme").active
local web = require("core.web")

local api = "https://www.steamgriddb.com/api/v2"
-- Each slot pairs its SteamGridDB search with Steam's filename suffix.
local slots = {
    portrait = { endpoint = "grids", suffix = "p", dimensions = "600x900,342x482,660x930" },
    wide = { endpoint = "grids", suffix = "", dimensions = "460x215,920x430" },
    hero = { endpoint = "heroes", suffix = "_hero" },
    logo = { endpoint = "logos", suffix = "_logo" },
    icon = { endpoint = "icons", suffix = "_icon" },
}
local animations = { [1] = "static", [3] = "static,animated" }
local tag_names = { "humor", "nsfw", "epilepsy" }

local function valid_id(id)
    return type(id) == "number" and id >= 1 and id <= 4294967295 and id % 1 == 0
end

local function api_get(path, key)
    assert(#key <= 256 and key:match("^[%w_%-]+$"), "Enter a valid SteamGridDB API key.")
    local response = web.get(api .. path, { Authorization = "Bearer " .. key }, false)
    if not response then error("Could not reach SteamGridDB. Try again.") end
    if response.status == 401 or response.status == 403 then error("SteamGridDB rejected the API key.") end
    if response.status == 404 then return '{"success":true,"data":[]}' end
    if response.status == 429 then error("SteamGridDB rate limit reached. Try again shortly.") end
    if response.status ~= 200 then error("SteamGridDB returned HTTP " .. response.status .. ".") end
    return response.body
end

---@ffi
---@param key string
---@param query string
---@return string
function search_artwork_games(key, query)
    active_theme()
    if #query == 0 or #query > 256 then error("Enter a game title.") end
    return api_get("/search/autocomplete/" .. web.encode(query), key)
end

-- tags adds up: 1 humor, 2 nsfw and 4 epilepsy let those in, 8 keeps to them alone, and 16 is the slot's
-- other kind: square covers in place of the usual shape, .ico files beside an icon's PNGs
---@ffi
---@param key string
---@param slot string
---@param platform string
---@param id number
---@param page number
---@param types number
---@param tags number
---@return string
function list_artwork(key, slot, platform, id, page, types, tags)
    active_theme()
    local spec = slots[slot]
    if not spec or (platform ~= "steam" and platform ~= "game") or not valid_id(id)
        or page < 0 or page > 100 or page % 1 ~= 0 then
        error("Invalid artwork request.")
    end
    local mimes = (slot == "logo" or slot == "icon") and "image%2Fpng" or "image%2Fpng,image%2Fjpeg"
    local animation = animations[types]
    if not animation or tags < 0 or tags > 31 or tags % 1 ~= 0 then error("Invalid artwork filters.") end
    if slot == "icon" and types ~= 1 then error("Animated icons are unavailable.") end
    if types == 3 then mimes = mimes .. ",image%2Fwebp" end
    local function has(bit) return math.floor(tags / bit) % 2 ~= 0 end
    local other = has(16)
    if other and slot == "icon" then mimes = mimes .. ",image%2Fvnd.microsoft.icon" end
    local filters = "?mimes=" .. mimes .. "&types=" .. animation
    local only = {}
    for i, name in ipairs(tag_names) do
        local on = has(2 ^ (i - 1))
        filters = filters .. "&" .. name .. "=" .. (on and "any" or "false")
        if on then only[#only + 1] = name end
    end
    if has(8) and #only > 0 then filters = filters .. "&oneoftag=" .. table.concat(only, ",") end
    if page > 0 then filters = filters .. string.format("&page=%.0f", page) end
    if spec.dimensions then filters = filters .. "&dimensions=" .. (other and "512x512,1024x1024" or spec.dimensions) end
    return api_get(string.format("/%s/%s/%.0f", spec.endpoint, platform, id) .. filters, key)
end

return { slots = slots, valid_id = valid_id }
