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
            text.value = "Steam"
            return hwnd == 7 and 5 or 0
        end,
        GetWindowThreadProcessId = function(_, pid) pid[0] = 1 end,
        IsWindow = function(hwnd) return closed and hwnd == 6 and 0 or 1 end,
        IsZoomed = function() return 0 end,
        SetWindowPos = function() end,
        DefWindowProcW = function() end,
        GetWindowLongPtrW = function(_, index) return window[index] end,
        SetWindowLongPtrW = function(_, index, value) window[index] = value end,
        SetWindowCompositionAttribute = function(_, data) window.accent = data.data.state return 1 end,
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
    kernel32 = {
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
print("Window blur checks passed")
