local active_theme = require("core.theme").active
local fs, utils = require("fs"), require("utils")

local in_one_go = 16 * 1024 * 1024
-- Millennium refuses a packed reply over 8 MiB: base64 makes this 7 MiB, with room for the packing.
-- Multiple of three so the base64 of a picture's parts joins without padding.
local in_one_message = 5 * 1024 * 1024 - 2

local folder = require("millennium").steam_path() .. "/millennium/"

local function download_path()
    return folder .. ".artwork-browser-" .. utils.uuid() .. ".download"
end

local function checked_body(body, size)
    if not body or #body ~= size then error("Artwork download failed: incomplete") end
    return body
end

local function get(url, limit, headers)
    if #url > 2048 or not url:match("^https://cdn2?%.steamgriddb%.com/[%w%._%-%/%%]+$") then
        error("Invalid SteamGridDB artwork URL.")
    end
    -- http.get cuts a body at its first zero byte, so images go through a file.
    local path = download_path()
    local response, problem = require("http").download(url, path, { timeout = 20, follow_redirects = false, headers = headers })
    local status = response and response.status
    local size = (status == 200 or status == 206) and response.bytes_written
    local body = size and (not limit or size <= limit) and utils.read_file(path)
    fs.remove(path)
    if status == 416 then return "", status end
    if not size then error("Artwork download failed: " .. (status and "HTTP " .. status or tostring(problem))) end
    if limit and size > limit then error("Artwork is too large.") end
    return checked_body(body, size), status
end

local gathered = {} -- URL -> { path, size, whole }
local PART = in_one_message -- Each part opens a connection, so large ones are faster.

local function drop(url)
    if gathered[url] then fs.remove(gathered[url].path) end
    gathered[url] = nil
end

-- Separate requests let Millennium answer other calls between parts. Return the next offset
-- (zero when complete), a colon and optionally the base64 chunk. Save and drop use the URL.
---@ffi
---@param url string
---@param from number
---@param send boolean
---@return string
function download_artwork_part(url, from, send)
    active_theme()
    if from == 0 then drop(url) end
    local entry = gathered[url] or { size = 0, path = download_path() }
    if from ~= entry.size or entry.whole then error("Invalid artwork download request.") end
    local body, status = get(url, nil, { Range = string.format("bytes=%.0f-%.0f", from, from + PART - 1) })
    -- A server ignoring Range sends the whole picture with status 200.
    if from > 0 and status == 200 then error("Artwork download failed: no parts") end
    if from == 0 and #body == 0 then error("Artwork download failed: empty") end
    gathered[url] = entry
    if #body > 0 and not utils.append_file(entry.path, body) then
        drop(url)
        error("Could not write the artwork download.")
    end
    entry.size = entry.size + #body
    entry.whole = status ~= 206 or #body < PART
    return string.format("%.0f:", entry.whole and 0 or entry.size) .. (send and utils.base64_encode(body) or "")
end

---@ffi
---@param url string
---@return boolean
function drop_artwork(url)
    active_theme()
    drop(url)
    return true
end

-- Only local artwork from older themes may fall back to a direct CDN download.
local function whole(url, allow_download)
    local entry = gathered[url]
    if entry and entry.whole then return checked_body(utils.read_file(entry.path), entry.size) end
    if allow_download then return (get(url, in_one_go)) end
end

-- Check the same signatures when saving a file received back from the theme.
local function format_of(bytes)
    if bytes:sub(1, 8) == "\137PNG\r\n\26\n" then return "png" end
    if bytes:sub(1, 3) == "\255\216\255" then return "jpg" end
    if bytes:sub(1, 4) == "\0\0\1\0" then return "ico" end -- the theme converts it to PNG
end

---@ffi
---@param url string
---@return string
function download_artwork(url)
    active_theme()
    local body = get(url, in_one_message)
    local format = format_of(body)
    if not format then error("Steam artwork must be a PNG or JPEG image.") end
    return format .. ":" .. utils.base64_encode(body)
end

-- Downloads Steam closed on: nothing else removes them
local function clear_downloads()
    for _, entry in ipairs(fs.list(folder) or {}) do
        if entry.is_file and entry.name:match("^%.artwork%-browser%-.+%.download$") then fs.remove(entry.path) end
    end
end

return { whole = whole, format_of = format_of, clear_downloads = clear_downloads }
