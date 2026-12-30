--[[
Steam's main, sign-in and Friends windows, dark from their first frame. Millennium adds the theme only once its
own settings have loaded, and Steam can show a window first, in its own look. So Millennium writes a style into
the page Steam opens each with (chunk~*.js, CreatePopup), before Steam draws anything there.

The style holds the colour of the theme's own cover (client/startup/first-paint.css, client/loader.js) until
that is up. Under another theme it goes as soon as Millennium reaches the window (data-millennium-plugin),
and after 5 s whatever happens. A Steam update that changes the code leaves Steam's own start.

Millennium reads these patches once, as the plugin loads, so the code they add asks for the theme itself: each
main window notes after 10 s whether the theme's scripts reached it (localStorage "se-first-frame"), and the
next start or Reload UI goes by that. So the first one after a theme switch still goes by the theme before.

The same goes for the Friends window Steam opens by itself: the theme stops that at a Reload UI
(client/friends/friends-background.js), but Steam can open it before the theme is there.
]]
local function style(colour)
    return "\"<style>"
        .. "html:not([data-millennium-plugin])::before,"
        .. "html:has(>head>script[src*='/themes/Steam-Enhanced']):not([data-se-entrance]):not([data-se-styled])::before{"
        .. "content:'';position:fixed;inset:0;z-index:2147483646;background:" .. colour .. ";"
        .. "animation:se-first-frame 5s step-end forwards}"
        .. "@keyframes se-first-frame{to{visibility:hidden}}</style>\""
end

-- Until a window has left a note, the theme as the plugin loaded
local default = pcall(require("core.theme").active, true) and "1" or "0"
local ACTIVE = [[(localStorage.getItem("se-first-frame")??"]] .. default .. [[")==="1"]]

-- \2: Steam's own name for the window, the same in every language. \3: the window
local COVER = "(()=>{try{let main=\\2.startsWith(`SP Desktop_`);"
    .. "if(main)setTimeout(()=>{try{if(!\\3.closed)localStorage.setItem(\"se-first-frame\","
    .. "\\3.document.querySelector(\"script[src*='/themes/Steam-Enhanced']\")?\"1\":\"0\")}catch{}},1e4);"
    .. "if(" .. ACTIVE .. "){if(main)return" .. style("#0a0e16") .. ";"
    .. "if(\\2.startsWith(`SP DesktopLoginWindow_`)||\\2===`friendslist_uid0`)return" .. style("#171a20") .. "}"
    .. "}catch{}return\"\"})()"

-- The session the theme has started in already (se-friends-reopened): a Reload UI. At Steam's own start the
-- theme decides, as a window left open at exit comes back: it calls this too, with the session noted, but only
-- once Steam's restore has run (m_bRestoredPopupState)
local RELOADED = [[(()=>{try{let s=new URLSearchParams(location.search).get("CLIENT_SESSION");]]
    .. "return " .. ACTIVE .. [[&&!!s&&localStorage.getItem("se-friends-reopened")===s&&!this.UIStore.m_bRestoredPopupState}catch{return!1}})()]]

local friends = [[(ShowPopupFriendsListAtStartup\([\w$]+\)\{)]]

return {
    {
        file = [[chunk~[0-9a-f]+\.js$]],
        find = [[static CreatePopup\([\w$]+,[\s\S]+?<div id="popup_target"]],
        transforms = {
            {
                match = [[^(static CreatePopup\(([\w$]+),[\s\S]+?let ([\w$]+)=\([\w$]+\.owner_window\|\|window\)\.open\([\s\S]+?<head><title></title>)]],
                replace = "\\1`+" .. COVER .. "+`",
            },
        },
    },
    {
        file = [[chunk~[0-9a-f]+\.js$]],
        find = friends,
        -- The space: Millennium reads \1if as a group of that name, which is empty
        transforms = { { match = friends, replace = [[\1 if(]] .. RELOADED .. ")return;" } },
    },
}
