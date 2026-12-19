-- A game's achievement groups from Steam Hunters (steamhunters.com), for the theme's grouped
-- Achievements page (client/achievements/achievements-groups.js). Its API sends no CORS header to
-- Steam's windows, so a page can't read it itself. Only the game's appid goes out
local web = require("web")

---@ffi
--- A game's achievement groups by base game, DLC and update (Steam Hunters' GetAchievementGroups):
--- { ok = true, json } with its answer as Steam Hunters wrote it, or { ok = false, status }
---@param appid string|number
---@return table
function GetAchievementGroups(appid)
    require("theme")()
    appid = tostring(appid or "")
    if not appid:match("^%d+$") or #appid > 10 then return { ok = false, status = 0 } end
    local answer = web.get("GetAchievementGroups " .. appid, "https://steamhunters.com/api/GetAchievementGroups/v1?appid=" .. appid, {
        ["Accept"] = "application/json",
        -- Steam Hunters' API answers a request from Steam; without these its firewall refuses it
        ["X-Requested-With"] = "Steam",
        ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36",
    })
    return answer.ok and { ok = true, json = answer.body } or answer
end
