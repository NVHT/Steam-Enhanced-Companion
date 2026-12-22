-- The Discussions card's addresses (backend/discussions.lua url_of). Run from the plugin's folder with
-- any Lua: luajit test/discussions.lua
package.path = "backend/?.lua;" .. package.path
package.preload.community = function() return {} end -- no network here
local url_of = require("discussions").url_of
local unpack = unpack or table.unpack

local APP = "https://steamcommunity.com/app/730/"
local cases = {
    { { 730, "", "", 1, "" }, APP .. "discussions/?fp=1" },
    { { 730, "4", "", 2, "" }, APP .. "discussions/4/?fp=2" },
    { { 730, "", "123", 3, "" }, APP .. "discussions/0/123/?ctp=3" },
    { { 730, "4", "123", 1, "" }, APP .. "discussions/4/123/?ctp=1" },
    { { 730, "trading", "", 1, "" }, APP .. "tradingforum/?fp=1" },
    { { 730, "events", "9", 1, "" }, APP .. "eventcomments/9/?ctp=1" },
    { { 730, "workshop", "", 1, "" }, "https://steamcommunity.com/workshop/discussions/18446744073709551615/?fp=1&appid=730" },
    { { 730, "workshop", "9", 2, "" }, "https://steamcommunity.com/workshop/discussions/18446744073709551615/9/?ctp=2&appid=730" },
    { { 730, "4", "", 1, "a b&c" }, APP .. "discussions/search/?q=a%20b%26c&p=1" },
    { { "73x", "", "", 1, "" }, nil },
    { { 730, "other", "", 1, "" }, nil },
    { { 730, "", "12a", 1, "" }, nil },
    { { 730, "", "", 0, "" }, nil },
}
for i, case in ipairs(cases) do
    local got = url_of(unpack(case[1]))
    assert(got == case[2], ("case %d: %s, not %s"):format(i, tostring(got), tostring(case[2])))
end
print(#cases .. " passed")
