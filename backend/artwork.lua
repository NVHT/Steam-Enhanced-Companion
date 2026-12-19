local api = "https://www.steamgriddb.com/api/v2"
local endpoints = { portrait = "grids", wide = "grids", hero = "heroes", logo = "logos", icon = "icons" }
local dimensions = { portrait = "600x900,342x482,660x930", wide = "460x215,920x430" }

local function api_get(path, key)
    if #key == 0 or #key > 256 or not key:match("^[%w_%-]+$") then
        error("Enter a valid SteamGridDB API key.")
    end
    local response = require("http").get(api .. path, {
        headers = { Authorization = "Bearer " .. key },
        timeout = 12,
        follow_redirects = false,
    })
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
    require("theme")()
    if #query == 0 or #query > 256 then error("Enter a game title.") end
    return api_get("/search/autocomplete/" .. require("web").encode(query), key)
end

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
    require("theme")()
    local endpoint = endpoints[slot]
    if not endpoint or (platform ~= "steam" and platform ~= "game")
        or id < 1 or id > 4294967295 or id % 1 ~= 0
        or page < 0 or page > 100 or page % 1 ~= 0 then
        error("Invalid artwork request.")
    end
    local mimes = (slot == "logo" or slot == "icon") and "image%2Fpng" or "image%2Fpng,image%2Fjpeg"
    local animation = ({ [1] = "static", [2] = "animated", [3] = "static,animated" })[types or 1]
    tags = tags or 0
    if not animation or tags < 0 or tags > 7 or tags % 1 ~= 0 then error("Invalid artwork filters.") end
    if slot == "icon" and types and types ~= 1 then error("Animated icons are unavailable.") end
    if types == 2 then mimes = "image%2Fwebp"
    elseif types == 3 then mimes = mimes .. ",image%2Fwebp" end
    local filters = "?mimes=" .. mimes .. "&types=" .. animation
        .. "&humor=" .. (tags % 2 ~= 0 and "any" or "false")
        .. "&nsfw=" .. (math.floor(tags / 2) % 2 ~= 0 and "any" or "false")
        .. "&epilepsy=" .. (tags >= 4 and "any" or "false")
    if page > 0 then filters = filters .. string.format("&page=%.0f", page) end
    if dimensions[slot] then filters = filters .. "&dimensions=" .. dimensions[slot] end
    return api_get("/" .. endpoint .. "/" .. platform .. "/" .. string.format("%.0f", id) .. filters, key)
end

local function download_folder()
    return require("millennium").steam_path() .. "/millennium/"
end

local function download(url, limit)
    if #url > 2048 or not url:match("^https://cdn2?%.steamgriddb%.com/[%w%._%-%/%%]+$") then
        error("Invalid SteamGridDB artwork URL.")
    end
    -- http.get cuts a body at its first zero byte, so images go through a file.
    local fs, utils = require("fs"), require("utils")
    local path = download_folder() .. ".artwork-browser-" .. utils.uuid() .. ".download"
    local response = require("http").download(url, path, { timeout = 20, follow_redirects = false })
    local size = response and response.status == 200 and response.bytes_written
    local body = size and size <= limit and utils.read_file(path)
    fs.remove(path)
    if not size then error("Artwork download failed.") end
    if size > limit then error("Artwork exceeds the download limit.") end
    if not body or #body ~= size then error("Artwork download failed.") end
    return body
end

---@ffi
---@param url string
---@return string
function download_artwork(url)
    require("theme")()
    local body = download(url, 4 * 1024 * 1024)
    local format
    if body:sub(1, 8) == "\137PNG\r\n\26\n" then format = "png"
    elseif body:sub(1, 3) == "\255\216\255" then format = "jpg"
    else error("Steam artwork must be a PNG or JPEG image.") end
    return format .. ":" .. require("utils").base64_encode(body)
end

local grid_suffix = { portrait = "p", wide = "", hero = "_hero", logo = "_logo", icon = "_icon" }

local function grid_path(account_id, app_id, slot)
    if not grid_suffix[slot]
        or account_id < 1 or account_id > 4294967295 or account_id % 1 ~= 0
        or app_id < 1 or app_id > 4294967295 or app_id % 1 ~= 0 then
        error("Invalid Steam artwork save request.")
    end
    local fs = require("fs")
    local config = require("millennium").steam_path() .. string.format("/userdata/%.0f/config", account_id)
    if fs.is_symlink(config) or not fs.is_directory(config) then error("Steam's active account folder could not be found.") end
    local grid = config .. "/grid"
    if fs.is_symlink(grid) or (not fs.is_directory(grid) and not fs.create_directory(grid)) then
        error("Could not open Steam's custom artwork folder.")
    end

    return grid .. "/"
end

local function replace(bytes, target, alternate)
    local fs, utils = require("fs"), require("utils")
    local token = ".artwork-browser-" .. utils.uuid()
    local pending = target .. token .. ".pending"
    if not utils.write_file(pending, bytes) or utils.read_file(pending) ~= bytes then
        fs.remove(pending)
        error("Could not write artwork to Steam's custom artwork folder.")
    end

    local moved = {}
    local function rollback()
        fs.remove(pending)
        for i = #moved, 1, -1 do
            fs.rename(moved[i] .. token, moved[i])
        end
        error("Could not replace Steam's custom artwork.")
    end
    for _, path in ipairs({ target, alternate }) do
        if fs.exists(path) then
            if not fs.is_file(path) or fs.is_symlink(path) or not fs.rename(path, path .. token) then rollback() end
            moved[#moved + 1] = path
        end
    end
    if not fs.rename(pending, target) then rollback() end
    for _, path in ipairs(moved) do fs.remove(path .. token) end
    return true
end

---@ffi
---@param account_id number
---@param app_id number
---@param slot string
---@param format string
---@param base64 string
---@return boolean
function save_artwork_file(account_id, app_id, slot, format, base64)
    require("theme")()
    if (format ~= "png" and format ~= "jpg") or #base64 > 5592408 then
        error("Invalid Steam artwork save request.")
    end
    local bytes = require("utils").base64_decode(base64)
    local signature = format == "png" and "\137PNG\r\n\26\n" or "\255\216\255"
    if not bytes or #bytes > 4 * 1024 * 1024 or bytes:sub(1, #signature) ~= signature then
        error("Invalid Steam artwork image.")
    end
    local stem = grid_path(account_id, app_id, slot) .. string.format("%.0f", app_id) .. grid_suffix[slot]
    return replace(bytes, stem .. "." .. format, stem .. (format == "png" and ".jpg" or ".png"))
end

-- Keep animated files intact and out of Steam's native artwork slots.
---@ffi
---@param account_id number
---@param app_id number
---@param slot string
---@param url string
---@return string
function save_local_artwork(account_id, app_id, slot, url)
    require("theme")()
    local grid = grid_path(account_id, app_id, slot)
    local icon = slot == "icon"
    local bytes = download(url, (icon and 4 or 16) * 1024 * 1024)
    if icon then
        if bytes:sub(1, 8) ~= "\137PNG\r\n\26\n" or bytes:sub(13, 16) ~= "IHDR"
            or bytes:sub(-8, -5) ~= "IEND" then error("Expected a PNG icon.") end
    elseif bytes:sub(1, 4) ~= "RIFF" or bytes:sub(9, 12) ~= "WEBP"
        or not bytes:sub(13, 16):match("^VP8[ XL]$") then
        error("Expected WebP artwork.")
    else
        local a, b, c, d = bytes:byte(5, 8)
        if a + 256 * (b + 256 * (c + 256 * d)) ~= #bytes - 8 then error("Incomplete WebP artwork.") end
    end
    require("theme")()
    local name = string.format("%.0f_se_%s.%s", app_id, slot, icon and "png" or "webp")
    replace(bytes, grid .. name)
    return "/customimages/" .. name .. "?v=" .. require("utils").uuid()
end

-- Downloads Steam closed on: nothing else removes them
local function clear_downloads()
    local fs = require("fs")
    for _, entry in ipairs(fs.list(download_folder()) or {}) do
        if entry.is_file and entry.name:match("^%.artwork%-browser%-.+%.download$") then fs.remove(entry.path) end
    end
end

return { clear_downloads = clear_downloads }
