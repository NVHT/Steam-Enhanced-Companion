-- A game's achievement groups from Steam Hunters (steamhunters.com), for the theme's grouped
-- Achievements page (client/achievements/achievements-groups.js). Its API sends no CORS header to
-- Steam's windows, so a page can't read it itself. Only the game's appid goes out
local logger = require("logger")
local http = require("http")

---@ffi
--- A game's achievement groups by base game, DLC and update (Steam Hunters' GetAchievementGroups):
--- { ok = true, json } with its answer as Steam Hunters wrote it, or { ok = false, status }
---@param appid string|number
---@return table
function GetAchievementGroups(appid)
    require("theme")()
    appid = tostring(appid or "")
    if not appid:match("^%d+$") or #appid > 10 then return { ok = false, status = 0 } end
    local response, err = http.get("https://steamhunters.com/api/GetAchievementGroups/v1?appid=" .. appid, {
        headers = {
            ["Accept"] = "application/json",
            -- Steam Hunters' API answers a request from Steam; without these its firewall refuses it
            ["X-Requested-With"] = "Steam",
            ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36",
        },
        -- Short: the plugin's calls wait in turn, so a hung site would hold back the windows' blur
        timeout = 8,
    })
    if not response or response.status ~= 200 then
        logger:warn("GetAchievementGroups " .. appid .. ": " .. (response and ("HTTP " .. response.status) or tostring(err)))
        return { ok = false, status = response and response.status or 0 }
    end
    return { ok = true, json = response.body }
end
