local api = "https://www.steamgriddb.com/api/v2"
local endpoints = { portrait = "grids", wide = "grids", hero = "heroes", logo = "logos", icon = "icons" }
local dimensions = { portrait = "600x900,342x482,660x930", wide = "460x215,920x430" }
-- Themes before download_artwork_part ask for a picture in one go: what a slow connection has a chance at in
-- the time it gets, and what fits as base64 in one of Millennium's messages (16 MiB at most)
local in_one_go = 16 * 1024 * 1024
local in_one_message = 11 * 1024 * 1024
local tag_names = { "humor", "nsfw", "epilepsy" }

local function api_get(path, key)
    if #key == 0 or #key > 256 or not key:match("^[%w_%-]+$") then
        error("Enter a valid SteamGridDB API key.")
    end
    local response = require("http").get(api .. path, {
        headers = { Authorization = "Bearer " .. key },
        timeout = 8, -- short, as web.lua's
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
    require("theme")()
    local endpoint = endpoints[slot]
    if not endpoint or (platform ~= "steam" and platform ~= "game")
        or id < 1 or id > 4294967295 or id % 1 ~= 0
        or page < 0 or page > 100 or page % 1 ~= 0 then
        error("Invalid artwork request.")
    end
    local mimes = (slot == "logo" or slot == "icon") and "image%2Fpng" or "image%2Fpng,image%2Fjpeg"
    local animation = ({ [1] = "static", [3] = "static,animated" })[types]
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
    if dimensions[slot] then filters = filters .. "&dimensions=" .. (other and "512x512,1024x1024" or dimensions[slot]) end
    return api_get("/" .. endpoint .. "/" .. platform .. "/" .. string.format("%.0f", id) .. filters, key)
end

local function download_folder()
    return require("millennium").steam_path() .. "/millennium/"
end

local function download_path()
    return download_folder() .. ".artwork-browser-" .. require("utils").uuid() .. ".download"
end

-- Returns the body and its HTTP status
local function get(url, limit, headers)
    if #url > 2048 or not url:match("^https://cdn2?%.steamgriddb%.com/[%w%._%-%/%%]+$") then
        error("Invalid SteamGridDB artwork URL.")
    end
    -- http.get cuts a body at its first zero byte, so images go through a file.
    local path = download_path()
    -- Long for a large image, though Millennium holds the plugin's other answers until it is in (web.lua)
    local response, problem = require("http").download(url, path, { timeout = 20, follow_redirects = false, headers = headers })
    local status = response and response.status
    local size = (status == 200 or status == 206) and response.bytes_written
    local body = size and (not limit or size <= limit) and require("utils").read_file(path)
    require("fs").remove(path)
    if status == 416 then return "", status end
    if not size then error("Artwork download failed: " .. (status and "HTTP " .. status or tostring(problem))) end
    if limit and size > limit then error("Artwork is too large.") end
    if not body or #body ~= size then error("Artwork download failed: incomplete") end
    return body, status
end

-- By address: the file a picture is gathered in, how much of it is in, and whether that is all
local gathered = {}
local PART = 1024 * 1024 - 1 -- of three bytes, so the parts' base64 joins up

local function drop(url)
    if gathered[url] then require("fs").remove(gathered[url].path) end
    gathered[url] = nil
end

-- The next part of a picture of any size, from the byte `from` on. Each is short, so other calls are answered
-- in between and a slow connection only has to manage one at a time. Answers "<next from>:<the part as base64>",
-- the next from 0 once the whole picture is in; the base64 only if asked for. Then save_local_artwork or
-- save_artwork_file takes the address, and drop_artwork clears the file.
---@ffi
---@param url string
---@param from number
---@param send boolean
---@return string
function download_artwork_part(url, from, send)
    require("theme")()
    if from == 0 then drop(url) end
    local entry = gathered[url] or { size = 0, path = download_path() }
    if from ~= entry.size or entry.whole then error("Invalid artwork download request.") end
    local body, status = get(url, nil, { Range = string.format("bytes=%.0f-%.0f", from, from + PART - 1) })
    -- A server that sends the whole picture regardless answers 200
    if from > 0 and status == 200 then error("Artwork download failed: no parts") end
    if #body > 0 and not require("utils").append_file(entry.path, body) then
        require("fs").remove(entry.path)
        gathered[url] = nil
        error("Could not write the artwork download.")
    end
    gathered[url] = entry
    entry.size = entry.size + #body
    entry.whole = status ~= 206 or #body < PART
    if entry.size == 0 then
        drop(url)
        error("Artwork download failed: empty")
    end
    return string.format("%.0f:", entry.whole and 0 or entry.size) .. (send and require("utils").base64_encode(body) or "")
end

---@ffi
---@param url string
---@return boolean
function drop_artwork(url)
    require("theme")()
    drop(url)
    return true
end

-- A picture gathered in parts, or nil when it isn't
local function whole(url)
    local entry = gathered[url]
    if not entry or not entry.whole then return end
    local body = require("utils").read_file(entry.path)
    if not body or #body ~= entry.size then error("Artwork download failed: incomplete") end
    return body
end

---@ffi
---@param url string
---@return string
function download_artwork(url)
    require("theme")()
    local body = get(url, in_one_message)
    local format
    if body:sub(1, 8) == "\137PNG\r\n\26\n" then format = "png"
    elseif body:sub(1, 3) == "\255\216\255" then format = "jpg"
    elseif body:sub(1, 4) == "\0\0\1\0" then format = "ico" -- the theme draws it as a PNG to save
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
    for _, path in ipairs({ target, alternate }) do
        if fs.exists(path) and (not fs.is_file(path) or fs.is_symlink(path)) then
            error("Could not replace Steam's custom artwork.")
        end
    end
    local pending = target .. ".artwork-browser-" .. utils.uuid() .. ".pending"
    if not utils.write_file(pending, bytes) or utils.read_file(pending) ~= bytes then
        fs.remove(pending)
        error("Could not write artwork to Steam's custom artwork folder.")
    end
    -- Straight over the old file, so there's never a moment without one
    if not fs.rename(pending, target) then
        fs.remove(pending)
        error("Could not replace Steam's custom artwork.")
    end
    if alternate then fs.remove(alternate) end
    if alternate and fs.exists(alternate) then
        error("Could not remove Steam's previous custom artwork.")
    end
    return true
end

---@ffi
---@param account_id number
---@param app_id number
---@param slot string
---@param format string
---@param base64 string the picture, or the address of one gathered in parts
---@return boolean
function save_artwork_file(account_id, app_id, slot, format, base64)
    require("theme")()
    if format ~= "png" and format ~= "jpg" then error("Invalid Steam artwork save request.") end
    local bytes = whole(base64) or require("utils").base64_decode(base64)
    local signature = format == "png" and "\137PNG\r\n\26\n" or "\255\216\255"
    if not bytes or bytes:sub(1, #signature) ~= signature then
        error("Invalid Steam artwork image.")
    end
    local stem = grid_path(account_id, app_id, slot) .. string.format("%.0f", app_id) .. grid_suffix[slot]
    return replace(bytes, stem .. "." .. format, stem .. (format == "png" and ".jpg" or ".png"))
end

-- Keep animated files intact and out of Steam's native artwork slots.
-- A picture can also come as a data URL, up to 8 MiB: an icon the theme has drawn as a PNG, or a WebP of the user's own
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
    local given = #url <= 11184840 and url:match("^data:image/" .. (icon and "png" or "webp") .. ";base64,([%w+/]+=*)$")
    local bytes = given and require("utils").base64_decode(given) or whole(url) or get(url, in_one_go)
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
