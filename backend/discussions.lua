-- A game's Steam Community discussions for the overlay's Discussions card (client/overlay/overlay-discussions.js)
local community = require("community")

-- A forum's place: a numbered one under discussions/, Trading, the events' comments and the Workshop's
-- apart (the Workshop's outside the game's pages, the game named in its query)
local PLACES = { trading = "tradingforum/", events = "eventcomments/", workshop = "" }
local WORKSHOP = "https://steamcommunity.com/workshop/discussions/18446744073709551615/"

local function encode(text)
    return (text:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
end

-- The page's address, with a query for community.get to add the language to; nil for arguments it refuses
local function url_of(appid, forum, topic, page, query)
    appid, forum, topic = tostring(appid or ""), tostring(forum or ""), tostring(topic or "")
    page, query = tonumber(page) or 1, tostring(query or "")
    if not appid:match("^%d+$") or #appid > 10 then return nil end
    if not (forum:match("^%d*$") or PLACES[forum]) or #forum > 20 or not topic:match("^%d*$") or #topic > 20 then return nil end
    if page < 1 or page > 100000 or #query > 200 then return nil end
    local app = "https://steamcommunity.com/app/" .. appid .. "/"
    local tail = topic ~= "" and (topic .. "/?ctp=" .. page) or ("?fp=" .. page)
    if query ~= "" then return app .. "discussions/search/?q=" .. encode(query) .. "&p=" .. page end
    if forum == "workshop" then return WORKSHOP .. tail .. "&appid=" .. appid end
    if forum == "" and topic == "" then return app .. "discussions/" .. tail end
    return app .. (PLACES[forum] or ("discussions/" .. (forum ~= "" and forum or "0") .. "/")) .. tail
end

---@ffi
--- A page of a game's discussions in a Steam language: a forum's topics (`topic` empty), a topic's
--- replies (`topic` its id), or what a search found (`query` set). Only the ids, the page and the
--- searched words go out, never who you are
---@param appid string|number
---@param forum string|number a forum's number, or "trading" / "events" / "workshop"
---@param topic string|number
---@param page string|number
---@param query string
---@param language string
---@return table
function GetDiscussions(appid, forum, topic, page, query, language)
    require("theme")()
    local url = url_of(appid, forum, topic, page, query)
    if not url then return { ok = false } end
    return community.get("GetDiscussions " .. tostring(appid), url, language)
end

return { url_of = url_of } -- for test/discussions.lua
