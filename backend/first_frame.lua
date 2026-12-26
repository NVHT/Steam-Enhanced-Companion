--[[
Steam's main and sign-in windows, dark from their first frame. Millennium adds the theme only once its own
settings have loaded, and Steam can show a window first, in its own look. So Millennium writes a style into
the page Steam opens each with (chunk~*.js, CreatePopup), before Steam draws anything there.

The style holds the colour of the theme's own cover (client/startup/first-paint.css, client/loader.js) until
that is up. Under another theme it goes as soon as Millennium reaches the window (data-millennium-plugin),
and after 5 s whatever happens. A Steam update that changes the code leaves Steam's own start.
]]
local function style(colour)
    return "\"<style>"
        .. "html:not([data-millennium-plugin])::before,"
        .. "html:has(>head>script[src*='/themes/Steam-Enhanced']):not([data-se-entrance]):not([data-se-styled])::before{"
        .. "content:'';position:fixed;inset:0;z-index:2147483646;background:" .. colour .. ";"
        .. "animation:se-first-frame 5s step-end forwards}"
        .. "@keyframes se-first-frame{to{visibility:hidden}}</style>\""
end

-- Read by Millennium as the plugin loads: a theme picked later takes effect at the next Steam start
if not pcall(require("theme"), true) then return {} end

return {
    {
        file = [[chunk~[0-9a-f]+\.js$]],
        find = [[static CreatePopup\([\w$]+,[\s\S]+?<div id="popup_target"]],
        transforms = {
            {
                -- \2: Steam's own name for the window, the same in every language
                match = [[^(static CreatePopup\(([\w$]+),[\s\S]+?<head><title></title>)]],
                replace = "\\1`+(\\2?.startsWith(`SP Desktop_`)?" .. style("#0a0e16")
                    .. ":\\2?.startsWith(`SP DesktopLoginWindow_`)?" .. style("#171a20") .. ":\"\")+`",
            },
        },
    },
}
