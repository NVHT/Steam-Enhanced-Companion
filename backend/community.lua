-- A Steam Community page for the overlay's cards (guides.lua, discussions.lua). The Community's pages
-- send no CORS header for Steam's own windows, so a page can't read them itself. Read signed out
local logger = require("logger")
local http = require("http")

local M = {}

-- `url` already has a query; `language` a Steam language, English when it isn't one.
-- Returns { ok = true, html } or { ok = false, status }
function M.get(label, url, language)
    language = tostring(language or "")
    if not language:match("^%l+$") then language = "english" end
    local response, err = http.get(url .. "&l=" .. language, {
        headers = {
            ["Accept"] = "text/html",
            -- Without it the Community answers 429 to every request
            ["Accept-Language"] = "en",
            -- What a signed-out reader sets to pass a mature game's content check: else its pages are the check alone
            ["Cookie"] = "wants_mature_content=1",
        },
        -- Short: the plugin's calls wait in turn, so a hung Community would hold back the windows' blur
        timeout = 8,
    })
    if not response or response.status ~= 200 then
        logger:warn(label .. ": " .. (response and ("HTTP " .. response.status) or tostring(err)))
        return { ok = false, status = response and response.status or 0 }
    end
    return { ok = true, html = response.body }
end

return M
