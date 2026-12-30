--[[
Steam's main window, made see-through on Linux for the blurred desktop (blur/x11.lua). Steam does that on
Windows alone, and makes the window before any theme script runs. On Linux its Composited flag draws over black
without TransparentParentWindow (seen 2026-12-26). So Millennium adds both, after the line that decides it (chunk~*.js), as it does for first_frame.lua: the theme's own settings, where Window
Backdrop is Desktop with Main Window among the blurred ones. Read as Steam starts, so a change of them needs a
Steam restart. A Steam update that changes the line leaves the window solid.
]]
-- Only settings off their default are kept: no blur-windows is all of them (client/shared/settings/settings.js)
local WANTED = [[(()=>{try{let v=JSON.parse(localStorage.getItem("se-settings")).values,w=v["blur-windows"];]]
    .. [[return v.backdrop==="clear"&&v.glass!=="off"&&(!w||w.includes("main"))}catch{return!1}})()]]

if require("ffi").os ~= "Linux" or not pcall(require("core.theme").active, true) then return {} end

-- (isWindows()||underlay)&&(flags|=Flags.Composited)
local line = [[(\([\w$]+\(\)\|\|[\w$]+\)&&\(([\w$]+\|=([\w$]+)\.Composited)\))]]
return {
    {
        file = [[chunk~[0-9a-f]+\.js$]],
        find = line,
        transforms = { { match = line, replace = [[(\1,]] .. WANTED .. [[&&(\2|\3.TransparentParentWindow))]] } },
    },
}
