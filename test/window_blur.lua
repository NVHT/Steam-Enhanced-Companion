-- A blurred window gets its own settings back (backend/window_blur.lua). Windows is faked here. Run from
-- the plugin's folder with any Lua: luajit test/window_blur.lua
package.path = "backend/?.lua;" .. package.path
package.loaded.theme = function() end

local SYSMENU = 0x80000
local function has(value) return value % (2 * SYSMENU) >= SYSMENU end
package.loaded.bit = {
    band = function(value, mask)
        if mask == SYSMENU then return has(value) and SYSMENU or 0 end
        return has(value) and value - SYSMENU or value -- the mask is bnot(SYSMENU)
    end,
    bor = function(value) return has(value) and value or value + SYSMENU end,
    bnot = function(value) return -value - 1 end,
}

local STYLE, CORNERS, DARK, BACKDROP = -16, 33, 20, 38
local build, window, closed = 22631, nil, false
local title, visible, awareness = "Steam", true, "as it was"
local marked, ticks, loses, period = 0, 0, 0, 0
local function fresh()
    window = { [STYLE] = SYSMENU + 5, [CORNERS] = 3, [DARK] = 0, [BACKDROP] = 0, accent = 0, frame = 1 }
end
local libraries = {
    user32 = {
        -- 6 closes as the first search reaches it, which ends that search before 7
        FindWindowExW = function(_, after)
            if after == nil then return closed and 7 or 6 end
            closed = true
        end,
        GetWindowTextW = function(hwnd, text)
            text.value = title
            return hwnd == 7 and #title or 0
        end,
        GetWindowThreadProcessId = function(_, pid) pid[0] = 1 end,
        IsWindow = function(hwnd) return closed and hwnd == 6 and 0 or 1 end,
        IsZoomed = function() return 0 end,
        IsWindowVisible = function() return visible and 1 or 0 end,
        GetClassNameW = function(_, text) text.value = "SDL_app" return 7 end,
        GetClientRect = function(_, rect) rect.right, rect.bottom = 540, 780 return 1 end,
        SetThreadDpiAwarenessContext = function(context) local before = awareness awareness = context return before end,
        SetWindowPos = function() end,
        DefWindowProcW = function() marked = marked + 1 end,
        GetWindowInfo = function(_, info) info.status = ticks < loses and 1 or 0 return 1 end,
        GetWindowLongPtrW = function(_, index) return window[index] end,
        SetWindowLongPtrW = function(_, index, value) window[index] = value end,
        SetWindowCompositionAttribute = function(_, data) window.accent, window.color, window.flags = data.data.state, data.data.color, data.data.flags return 1 end,
    },
    dwmapi = {
        DwmGetWindowAttribute = function(_, attribute, value) value[0] = window[attribute] return 0 end,
        DwmSetWindowAttribute = function(_, attribute, value)
            if attribute == BACKDROP and build < 22621 then return -1 end
            window[attribute] = value[0]
            return 0
        end,
        DwmExtendFrameIntoClientArea = function(_, margins) window.frame = margins[0] end,
    },
    winmm = { timeBeginPeriod = function() period = period + 1 end, timeEndPeriod = function() period = period - 1 end },
    kernel32 = {
        Sleep = function(ms) ticks = ticks + ms end,
        GetTickCount64 = function() return ticks end,
        OpenProcess = function() return 1 end,
        CloseHandle = function() end,
        QueryFullProcessImageNameW = function(_, _, name) name.value = "C:\\Steam\\steamwebhelper.exe" return 1 end,
        WideCharToMultiByte = function(_, _, wide, _, out) if out then out.value = wide.value end return 1 end,
    },
    ntdll = { RtlGetVersion = function(info) info.build = build return 0 end },
}
package.loaded.ffi = {
    os = "Windows",
    cdef = function() end,
    load = function(name) return libraries[name] end,
    new = function(_, value) return type(value) == "table" and value or { [0] = value } end,
    sizeof = function() return 0 end,
    cast = function(_, value) return value end,
    string = function(value) return value.value end,
}

for _, case in ipairs({ { 22631, "mica" }, { 19045, "acrylic" } }) do
    build = case[1]
    fresh()
    local before = {}
    for key, value in pairs(window) do before[key] = value end
    package.loaded.window_blur = nil
    local blur = require("window_blur")
    for _, undo in ipairs({ function() return SetBlur("Steam", false, "") end, blur.clear_all }) do
        assert(SetBlur("Other", true, case[2]) == 0)
        closed = false
        -- Twice, as each resize does: what's kept is from before the first
        assert(SetBlur("Steam", true, case[2]) == 1 and SetBlur("Steam", true, case[2]) == 1)
        assert(window[CORNERS] == 2 and window.frame ~= 1)
        if build >= 22621 then assert(window[BACKDROP] == 2 and not has(window[STYLE]))
        else assert(window.accent == 4) end
        undo()
        for key, value in pairs(before) do
            assert(window[key] == value, ("build %d: %s is %s, not %s"):format(build, key, tostring(window[key]), tostring(value)))
        end
    end
end

-- Translucent: the clear accent alone, also from Mica, and the window's own settings back after
for _, case in ipairs({ 22631, 19045 }) do
    build, closed = case, false
    fresh()
    package.loaded.window_blur = nil
    require("window_blur")
    assert(SetBlur("Steam", true, "mica") == 1 and SetBlur("Steam", true, "translucent") == 1)
    assert(window.accent == 2 and window.flags == 2 and window.color == 0 and window[BACKDROP] == 0 and window.frame == 0 and has(window[STYLE]))
    assert(SetBlur("Steam", true, "mica") == 1 and window.accent == (case >= 22621 and 0 or 4))
    assert(SetBlur("Steam", true, "translucent") == 1 and SetBlur("Steam", false, "") == 1)
    assert(window.accent == 0 and window[CORNERS] == 3 and window[DARK] == 0 and window.frame == 1)
end

-- The chat's window has no title: found by its size on screen, give or take a rounded pixel
title = ""
fresh()
assert(SetBlurSized(538, 781, true, "mica") == 1 and window.accent == 4)
assert(SetBlurSized(538, 700, false, "") == 0 and SetBlurSized(nil, 780, false, "") == 0)
visible = false
assert(SetBlurSized(540, 780, false, "") == 0 and window.accent == 4)
visible = true
assert(SetBlurSized(540, 780, false, "") == 1 and window.accent == 0)
title = "Steam"
assert(SetBlurSized(540, 780, true, "mica") == 0 and awareness == "as it was")

-- A menu takes the focus: the window is marked active again once, as soon as it loses the mark. The wait ends by itself
build, closed = 22631, false
fresh()
package.loaded.window_blur = nil
require("window_blur")
assert(KeepActive("Steam") == false and ticks == 0) -- not blurred
assert(SetBlur("Steam", true, "acrylic") == 1)
marked, loses = 0, 30
assert(KeepActive("Steam") == true and ticks == 30 and marked == 1)
ticks, loses, marked = 0, math.huge, 0
assert(KeepActive("Steam") == false and ticks == 400 and marked == 0)
visible, ticks = false, 0
assert(KeepActive("Steam") == false and KeepActive("Other") == false and KeepActive(nil) == false and ticks == 0)
visible = true
assert(period == 0)
print("Window blur checks passed")
