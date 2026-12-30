local millennium, utils = require("millennium"), require("utils")
local fs, json = require("fs"), require("json")
local theme = require("core.theme")
local settings = require("core.settings")
local release = require("updates.release")
local day = 24 * 60 * 60
local cached, worker, status -- Busy during work, pending_restart after installation.

local function enabled(config)
    local general = config.general
    if type(general) ~= "table" then return general == nil end
    local flag = general.checkForPluginAndThemeUpdates
    return flag == nil or flag == true
end

local function result(state, latest, reason)
    return { state = state, version = release.version, latest = latest, reason = reason }
end

local function recent(now)
    return cached and now >= cached.checkedAt and now - cached.checkedAt < day
end

-- Read the display cache, or save a new result. Installation always fetches fresh metadata.
local function disk_cache(record)
    local folder = utils.getenv("MILLENNIUM__CONFIG_PATH")
    if not folder or folder == "" then return end
    local path = folder .. "/steam-enhanced-companion-updates.json"
    if fs.is_symlink(path) then return end
    if record then
        if fs.exists(path) and not fs.is_file(path) then return end
        return require("core.replace")(path, json.encode(record), "." .. utils.uuid())
    end
    if not fs.is_file(path) or fs.file_size(path) > 1024 then return end
    local entry = json.decode(utils.read_file(path))
    if entry.version ~= release.version or type(entry.checkedAt) ~= "number" then return end
    local state, latest = entry.state, entry.latest
    if state == "failed" then
        latest = nil
    elseif release.is_newer(latest) then
        if state ~= "manual" and state ~= "available" then return end
    elseif state ~= "current" then return end
    cached = result(state, latest)
    cached.checkedAt = entry.checkedAt
end

-- A manual check bypasses both the preference and the daily cache. Never download a package here.
---@ffi
---@param manual boolean
---@return table
function CheckCompanionUpdate(manual)
    local config = settings()
    theme.active(false, config)
    if status then return status end
    if not release.version then return result("failed", nil, "version") end
    manual = manual == true
    if not manual and not enabled(config) then return result("disabled") end
    local now = math.floor(utils.time())
    status = result("busy")
    if not manual and not cached then pcall(disk_cache) end
    if manual or not recent(now) then
        local ok, info = pcall(release.latest)
        cached = ok and result(info.state, info.latest) or result("failed")
        cached.checkedAt = now
        pcall(disk_cache, cached) -- The daily limit still applies if the folder is read-only.
    end
    status = nil
    return cached
end

-- Bind the version on the button to the desktop's existing ThemeWindow registration.
---@ffi
---@param version string
---@param desktop string
---@return table
function InstallCompanionUpdate(version, desktop)
    if not theme.connected(desktop) then return result("failed", nil, "window") end
    if status then return status end
    if not cached or cached.state ~= "available" or version ~= cached.latest then
        return result("failed", nil, "offer")
    end
    status = result("busy")
    local ok, reason = pcall(function() return require("updates.install")(version, desktop) end)
    status = nil
    if not ok or reason then return result("failed", version, ok and reason or "install") end
    status = result("pending_restart", version)
    return status
end

-- No Lua timer in Millennium. On connection and subsequent activity, queue a due check after the
-- caller's reply. Keep the coroutine alive while the host holds its lua_State pointer.
return function(config)
    if not millennium.start_coroutine or not release.version or status or not enabled(config)
        or (worker and coroutine.status(worker) ~= "dead") or recent(utils.time()) then return end
    worker = coroutine.create(function() pcall(CheckCompanionUpdate, false) end)
    if not pcall(millennium.start_coroutine, worker) then worker = nil end
end
