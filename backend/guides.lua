-- Steam Community guides for the overlay's Guides card (client/overlay/overlay-guides.js)
local community = require("community")

---@ffi
--- A Steam Community guide's page in a Steam language, for the overlay's Guides card
--- (client/overlay/overlay-guides.js). Only a guide's id goes out
---@param id string|number
---@param language string
---@return table
function GetGuide(id, language)
    require("theme")()
    id = tostring(id or "")
    if not id:match("^%d+$") or #id > 20 then return { ok = false } end
    local page = community.get("GetGuide " .. id, "https://steamcommunity.com/sharedfiles/filedetails/?id=" .. id, language)
    -- The guide ends where its comments start: only what comes before goes back
    local comments = page.ok and page.html:find('class="commentthread_area"', 1, true)
    if comments then page.html = page.html:sub(1, comments - 1) end
    return page
end
