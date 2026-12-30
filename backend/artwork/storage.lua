local active_theme = require("core.theme").active
local catalog = require("artwork.catalog")
local downloads = require("artwork.downloads")
local replace = require("core.replace")
local fs, utils = require("fs"), require("utils")
local invalid_request = "Invalid Steam artwork save request."
local alternate_ext = { png = ".jpg", jpg = ".png" }

local function grid_path(account_id, app_id, slot)
    local spec = catalog.slots[slot]
    assert(spec and catalog.valid_id(account_id) and catalog.valid_id(app_id), invalid_request)
    local config = require("millennium").steam_path() .. string.format("/userdata/%.0f/config", account_id)
    if fs.is_symlink(config) or not fs.is_directory(config) then error("Steam's active account folder could not be found.") end
    local grid = config .. "/grid"
    if fs.is_symlink(grid) or (not fs.is_directory(grid) and not fs.create_directory(grid)) then
        error("Could not open Steam's custom artwork folder.")
    end
    return grid .. "/", spec.suffix
end

local function save(bytes, target, alternate)
    local replace_error = "Could not replace Steam's custom artwork."
    for _, path in ipairs({ target, alternate }) do
        assert(not fs.exists(path) or (fs.is_file(path) and not fs.is_symlink(path)), replace_error)
    end
    local ok, failed = replace(target, bytes, ".artwork-browser-" .. utils.uuid() .. ".pending")
    assert(ok, failed == "write" and "Could not write artwork to Steam's custom artwork folder." or replace_error)
    if alternate then
        fs.remove(alternate)
        if fs.exists(alternate) then error("Could not remove Steam's previous custom artwork.") end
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
    active_theme()
    local alternate = assert(alternate_ext[format], invalid_request)
    local bytes = downloads.whole(base64) or utils.base64_decode(base64)
    if not bytes or downloads.format_of(bytes) ~= format then error("Invalid Steam artwork image.") end
    local grid, suffix = grid_path(account_id, app_id, slot)
    local stem = grid .. string.format("%.0f%s", app_id, suffix)
    return save(bytes, stem .. "." .. format, stem .. alternate)
end

-- Keep animated files intact and out of Steam's native artwork slots.
-- Accept data URLs up to 8 MiB of image data, including icons drawn by the theme.
---@ffi
---@param account_id number
---@param app_id number
---@param slot string
---@param url string
---@return string
function save_local_artwork(account_id, app_id, slot, url)
    active_theme()
    local grid = grid_path(account_id, app_id, slot)
    local format = slot == "icon" and "png" or "webp"
    local given = #url <= 11184840 and url:match("^data:image/" .. format .. ";base64,([%w+/]+=*)$")
    local bytes = given and utils.base64_decode(given) or downloads.whole(url, true)
    if format == "png" then
        if downloads.format_of(bytes) ~= "png" or bytes:sub(13, 16) ~= "IHDR"
            or bytes:sub(-8, -5) ~= "IEND" then error("Expected a PNG icon.") end
    elseif bytes:sub(1, 4) ~= "RIFF" or bytes:sub(9, 12) ~= "WEBP"
        or not bytes:sub(13, 16):match("^VP8[ XL]$") then
        error("Expected WebP artwork.")
    else
        local a, b, c, d = bytes:byte(5, 8)
        if a + 256 * (b + 256 * (c + 256 * d)) ~= #bytes - 8 then error("Incomplete WebP artwork.") end
    end
    active_theme() -- The theme may have changed during the download.
    local name = string.format("%.0f_se_%s.%s", app_id, slot, format)
    save(bytes, grid .. name)
    return "/customimages/" .. name .. "?v=" .. utils.uuid()
end
