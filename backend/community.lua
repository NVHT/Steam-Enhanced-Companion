-- A Steam Community page for the overlay's cards (guides.lua, discussions.lua). The Community's pages
-- send no CORS header for Steam's own windows, so a page can't read them itself. Read signed out
local web = require("web")

local M = {}

-- `url` already has a query; `language` a Steam language, English when it isn't one.
-- Returns { ok = true, html } or { ok = false, status }
function M.get(label, url, language)
    language = tostring(language or "")
    if not language:match("^%l+$") then language = "english" end
    local page = web.get(label, url .. "&l=" .. language, {
        ["Accept"] = "text/html",
        -- Without it the Community answers 429 to every request
        ["Accept-Language"] = "en",
        -- What a signed-out reader sets to pass a mature game's content check: else its pages are the check alone
        ["Cookie"] = "wants_mature_content=1",
    })
    return page.ok and { ok = true, html = page.body } or page
end

return M
