--[[
Acrylic or Mica behind Steam's windows (Windows; on Linux KDE Plasma's and Hyprland's, x11_blur.lua). The theme (client/shared/window-blur.js) names one of
Steam's windows by its title, says whether it's blurred and by which material; this asks Windows for it.

Only windows of steamwebhelper.exe are touched. Each one's corner, dark-mode and system menu settings are
kept, and put back with the blur off as the plugin unloads (clear_all).
]]
local ffi = require("ffi")
local bit = require("bit")

local WINDOWS = ffi.os == "Windows"
local x11 = ffi.os == "Linux" and require("x11_blur")
local PER_MONITOR = -4 -- DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2: sizes in the screen's own pixels
local SIZE_SLACK = 3 -- px: the page rounds its size to CSS pixels
local HELPER = "steamwebhelper.exe"
local STEAM_CLASS = "SDL_app" -- Steam's own windows; CEF's helpers have other classes

local user32, dwmapi, kernel32, ntdll, winmm
if WINDOWS then
    ffi.cdef [[
        typedef struct { int state; int flags; uint32_t color; int animation; } SEC_ACCENT;
        typedef struct { int attribute; void* data; size_t size; } SEC_COMPOSITION;
        void* FindWindowExW(void* parent, void* after, const wchar_t* class_name, const wchar_t* title);
        int GetWindowTextW(void* hwnd, wchar_t* text, int count);
        int IsWindow(void* hwnd);
        int GetClassNameW(void* hwnd, wchar_t* name, int count);
        uint32_t GetWindowThreadProcessId(void* hwnd, uint32_t* pid);
        int SetWindowCompositionAttribute(void* hwnd, SEC_COMPOSITION* data);
        void* OpenProcess(uint32_t access, int inherit, uint32_t pid);
        int QueryFullProcessImageNameW(void* process, uint32_t flags, wchar_t* name, uint32_t* size);
        int CloseHandle(void* handle);
        int WideCharToMultiByte(uint32_t page, uint32_t flags, const wchar_t* text, int count, char* out, int size, const char* default_char, int* used_default);
        int32_t DwmGetWindowAttribute(void* hwnd, uint32_t attribute, void* value, uint32_t size);
        typedef struct { int left, right, top, bottom; } SEC_MARGINS;
        int32_t DwmExtendFrameIntoClientArea(void* hwnd, const SEC_MARGINS* margins);
        int32_t DwmSetWindowAttribute(void* hwnd, uint32_t attribute, const void* value, uint32_t size);
        intptr_t GetWindowLongPtrW(void* hwnd, int index);
        intptr_t SetWindowLongPtrW(void* hwnd, int index, intptr_t value);
        int SetWindowPos(void* hwnd, void* after, int x, int y, int cx, int cy, uint32_t flags);
        intptr_t DefWindowProcW(void* hwnd, uint32_t message, uintptr_t wparam, intptr_t lparam);
        int IsZoomed(void* hwnd);
        int IsWindowVisible(void* hwnd);
        typedef struct { int left, top, right, bottom; } SEC_RECT;
        int GetClientRect(void* hwnd, SEC_RECT* rect);
        void* SetThreadDpiAwarenessContext(void* context);
        typedef struct { uint32_t size, major, minor, build, platform; wchar_t service_pack[128]; } SEC_OS_VERSION;
        int32_t RtlGetVersion(SEC_OS_VERSION* info);
        typedef struct { uint32_t size; SEC_RECT window, client; uint32_t style, ex_style, status, border_x, border_y; uint16_t atom, version; } SEC_WINDOW_INFO;
        int GetWindowInfo(void* hwnd, SEC_WINDOW_INFO* info);
        void Sleep(uint32_t ms);
        uint64_t GetTickCount64();
        uint32_t timeBeginPeriod(uint32_t ms);
        uint32_t timeEndPeriod(uint32_t ms);
    ]]
    user32, dwmapi, kernel32, ntdll = ffi.load("user32"), ffi.load("dwmapi"), ffi.load("kernel32"), ffi.load("ntdll")
    winmm = ffi.load("winmm")
end

local UTF8 = 65001
local QUERY_LIMITED = 0x1000 -- PROCESS_QUERY_LIMITED_INFORMATION
local ACCENT_POLICY = 19 -- WCA_ACCENT_POLICY
local ACCENT_OFF, ACCENT_ACRYLIC = 0, 4
local FRAME_NONE, FRAME_STEAM = 0, 1
local CORNERS = 33 -- DWMWA_WINDOW_CORNER_PREFERENCE
local CORNERS_DEFAULT, CORNERS_ROUND = 0, 2
local DARK = 20 -- DWMWA_USE_IMMERSIVE_DARK_MODE: Mica's own tint follows it
local BACKDROP = 38 -- DWMWA_SYSTEMBACKDROP_TYPE (Windows 11 22H2+)
local BACKDROP_AUTO = 0
local BACKDROPS_BUILD = 22621 -- Windows 11 22H2: DWMWA_SYSTEMBACKDROP_TYPE
-- DWMSBT_TRANSIENTWINDOW (Windows 11's own acrylic, its menus'), DWMSBT_MAINWINDOW
local BACKDROPS = { acrylic = 3, mica = 2 }
local NCACTIVATE = 0x86 -- WM_NCACTIVATE
local KEEP_MS = 400 -- how long KeepActive waits for a menu to take the focus: the plugin's other calls wait too
-- ACCENT_ENABLE_TRANSPARENTGRADIENT: with no colour, what's behind the window as it is. Without an accent
-- Windows draws a see-through page over a solid ground
local ACCENT_CLEAR = 2
local USE_COLOUR = 2 -- its flag: without it Windows fills the window with a grey of its own. Acrylic takes its colour as it is
-- AABBGGRR. Alpha 1, not 0: Windows 10 draws no acrylic at 0. The theme's page lays the tint
local TINT = 0x01000000
local STYLE = -16 -- GWL_STYLE
local SYSMENU = 0x80000 -- WS_SYSMENU
-- SWP_NOSIZE | NOMOVE | NOZORDER | NOACTIVATE | FRAMECHANGED: the frame redrawn, nothing moved
local REFRAME = 0x37

local blurred = {} -- window address -> { hwnd, corners, dark, sysmenu } as they were
local NAME_SIZE = 1024
local name, name_size = WINDOWS and ffi.new("wchar_t[?]", NAME_SIZE), WINDOWS and ffi.new("uint32_t[1]")

local function utf8(wide)
    local size = kernel32.WideCharToMultiByte(UTF8, 0, wide, -1, nil, 0, nil, nil)
    if size <= 0 then return "" end
    local out = ffi.new("char[?]", size)
    kernel32.WideCharToMultiByte(UTF8, 0, wide, -1, out, size, nil, nil)
    return ffi.string(out)
end

-- Whether a window is Steam's; `known` keeps each process's answer through one search
local function is_steams(hwnd, known)
    local pid = ffi.new("uint32_t[1]")
    user32.GetWindowThreadProcessId(hwnd, pid)
    local id = tonumber(pid[0])
    if known[id] ~= nil then return known[id] end
    known[id] = false
    local process = kernel32.OpenProcess(QUERY_LIMITED, 0, id)
    if process ~= nil then
        name_size[0] = NAME_SIZE
        if kernel32.QueryFullProcessImageNameW(process, 0, name, name_size) ~= 0 then
            known[id] = utf8(name):lower():match("[^\\]+$") == HELPER
        end
        kernel32.CloseHandle(process)
    end
    return known[id]
end

local function set_accent(hwnd, state)
    local accent = ffi.new("SEC_ACCENT", {
        state = state, flags = state == ACCENT_CLEAR and USE_COLOUR or 0, color = state == ACCENT_ACRYLIC and TINT or 0,
    })
    local data = ffi.new("SEC_COMPOSITION", { attribute = ACCENT_POLICY, data = accent, size = ffi.sizeof(accent) })
    return user32.SetWindowCompositionAttribute(hwnd, data) ~= 0
end

-- Windows 11 only: Windows 10 refuses it, and its windows are square
local function set_corners(hwnd, corners)
    dwmapi.DwmSetWindowAttribute(hwnd, CORNERS, ffi.new("int[1]", corners), 4)
end

-- Steam gives its windows a 1 px frame (steamwebhelper.exe, as it makes one). With the acrylic on,
-- Windows fills the whole window with that frame's colour, over the blur: white in its light mode,
-- dark grey in dark. With no frame the blur shows
local function set_frame(hwnd, margin)
    dwmapi.DwmExtendFrameIntoClientArea(hwnd, ffi.new("SEC_MARGINS", margin, margin, margin, margin))
end

local function attribute_of(hwnd, attribute, default)
    local value = ffi.new("int[1]")
    if dwmapi.DwmGetWindowAttribute(hwnd, attribute, value, 4) ~= 0 then return default end
    return value[0]
end

local function set_attribute(hwnd, attribute, value)
    return dwmapi.DwmSetWindowAttribute(hwnd, attribute, ffi.new("int[1]", value), 4) == 0
end

-- The frame redrawn. Not on a maximised window: Steam then sizes its page to the whole window,
-- Windows' unseen borders too, past the screen's edges, instead of the work area
local function reframe(hwnd)
    if user32.IsZoomed(hwnd) == 0 then user32.SetWindowPos(hwnd, nil, 0, 0, 0, 0, REFRAME) end
end

local function has_sysmenu(hwnd)
    return bit.band(tonumber(user32.GetWindowLongPtrW(hwnd, STYLE)), SYSMENU) ~= 0
end

-- Windows draws a window's minimise, maximise and close buttons in its frame while it has a system
-- menu: over Mica's frame they'd show beside Steam's own. Snapping and the taskbar keep working
local function set_sysmenu(hwnd, on)
    if has_sysmenu(hwnd) == on then return end
    local style = tonumber(user32.GetWindowLongPtrW(hwnd, STYLE))
    user32.SetWindowLongPtrW(hwnd, STYLE, on and bit.bor(style, SYSMENU) or bit.band(style, bit.bnot(SYSMENU)))
    reframe(hwnd)
end

-- Windows draws Mica in full only on a window whose frame it marks active, else its flat inactive
-- fill. Steam's windows answer WM_NCACTIVATE themselves, so Windows never marks them; Windows' own
-- handling, called here, does. Steam never calls it, so the mark then stays, as Mica stays drawn
local function mark_active(hwnd)
    user32.DefWindowProcW(hwnd, NCACTIVATE, 1, 0)
end

-- Windows' backdrop is drawn in the window's frame: the frame stretched over the whole window lets it show
-- Marked active first: a backdrop set before it stays Mica's flat fill until set again
local function set_backdrop(hwnd, kind)
    mark_active(hwnd)
    if not set_attribute(hwnd, BACKDROP, kind) then return false end
    set_attribute(hwnd, DARK, 1)
    set_frame(hwnd, -1)
    set_sysmenu(hwnd, false)
    reframe(hwnd)
    return true
end

local function key_of(hwnd)
    return tostring(ffi.cast("uintptr_t", hwnd))
end

-- Whether Windows draws its own backdrops (Windows 11 22H2+), read once
local function backdrops_build()
    local info = ffi.new("SEC_OS_VERSION")
    info.size = ffi.sizeof(info)
    return ntdll.RtlGetVersion(info) == 0 and info.build >= BACKDROPS_BUILD
end
local has_backdrops = WINDOWS and backdrops_build()

-- Where Windows has no backdrops (Windows 10, Windows 11 before 22H2), every material is the older
-- acrylic, the accent. Where it has them, the accent is cleared first: without it Mica stopped
-- showing. Not where there are none: asked again (the theme does on each resize), the window would
-- lose its acrylic for a frame
local function blur(hwnd, material)
    local key = key_of(hwnd)
    local before = blurred[key]
        or {
            hwnd = hwnd, corners = attribute_of(hwnd, CORNERS, CORNERS_DEFAULT), dark = attribute_of(hwnd, DARK, 0),
            sysmenu = has_sysmenu(hwnd),
        }
    local kind = BACKDROPS[material] or BACKDROPS.acrylic
    local translucent = material == "translucent"
    if has_backdrops and not translucent then set_accent(hwnd, ACCENT_OFF) end
    if translucent or not set_backdrop(hwnd, kind) then
        if not set_accent(hwnd, translucent and ACCENT_CLEAR or ACCENT_ACRYLIC) then return false end
        set_attribute(hwnd, BACKDROP, BACKDROP_AUTO)
        set_frame(hwnd, FRAME_NONE)
        set_sysmenu(hwnd, before.sysmenu)
    end
    blurred[key] = before
    set_corners(hwnd, CORNERS_ROUND)
    return true
end

local function clear(hwnd)
    local key = key_of(hwnd)
    local before = blurred[key]
    if not before then return false end
    set_accent(hwnd, ACCENT_OFF)
    set_attribute(hwnd, BACKDROP, BACKDROP_AUTO)
    set_attribute(hwnd, DARK, before.dark)
    set_frame(hwnd, FRAME_STEAM)
    set_corners(hwnd, before.corners)
    set_sysmenu(hwnd, before.sysmenu)
    blurred[key] = nil
    return true
end

-- Windows gives a closed window's address to a new one: what's kept for a closed one goes
local function forget_closed()
    for key, entry in pairs(blurred) do
        if user32.IsWindow(entry.hwnd) == 0 then blurred[key] = nil end
    end
end

---@ffi
--- Whether the plugin is here and can blur; its version is millennium.toml's
---@return string
function Version()
    require("theme")()
    return (WINDOWS or x11 and x11.available()) and "1" or ""
end

-- Every top-level window. The search ends early at a window that closes meanwhile: then it starts over
-- (not EnumWindows: its callback crashes LuaJIT whenever its compiler is on)
local function windows()
    local list
    repeat
        list = {}
        local hwnd = user32.FindWindowExW(nil, nil, nil, nil)
        while hwnd ~= nil do
            list[#list + 1] = hwnd
            hwnd = user32.FindWindowExW(nil, hwnd, nil, nil)
        end
    until #list == 0 or user32.IsWindow(list[#list]) ~= 0
    return list
end

local class_name = WINDOWS and ffi.new("wchar_t[64]")
local function is_untitled(hwnd, title)
    return title == "" and user32.GetClassNameW(hwnd, class_name, 64) > 0 and utf8(class_name) == STEAM_CLASS
end

-- Blurs, or clears, every top-level Steam window `match(hwnd, title)` takes; how many it changed
local function each(match, on, material)
    forget_closed()
    local known, changed = {}, 0
    local text = ffi.new("wchar_t[512]")
    for _, hwnd in ipairs(windows()) do
        local title = user32.GetWindowTextW(hwnd, text, 512) > 0 and utf8(text) or ""
        if match(hwnd, title) and is_steams(hwnd, known) then
            if on and blur(hwnd, material) or not on and clear(hwnd) then changed = changed + 1 end
        end
    end
    return changed
end

---@ffi
--- Whether Windows draws its own backdrops (Windows 11 22H2+): its acrylic brings its own tint, the
--- older one on Windows 10 none
---@return boolean
function HasBackdrops()
    require("theme")()
    return has_backdrops == true
end

---@ffi
--- Whether "translucent" works on a Linux desktop that may have no blur (Windows always has it, as Version)
---@return boolean
function CanSeeThrough()
    require("theme")()
    return x11 and x11.available(true) or false
end

---@ffi
--- Blurs, or clears, every Steam window with this exact title; how many it changed. Material:
--- "acrylic" (also when left out), "mica" or "translucent"
---@param title string
---@param on boolean
---@param material string
---@return number
function SetBlur(title, on, material)
    require("theme")()
    if type(title) ~= "string" or title == "" then return 0 end
    if x11 then return x11.each(function(text) return text == title end, on, material) end
    if not WINDOWS then return 0 end
    return each(function(_, text) return text == title end, on, material)
end

---@ffi
--- As SetBlur, for every untitled Steam window: Windows gets no title for a context menu's, and
--- its page can't say where it is (Steam places it, unseen by the page). Hidden ones too: Steam
--- makes a menu's window once, hidden, and shows it again for each menu
---@param on boolean
---@param material string
---@return number
function SetBlurUntitled(on, material)
    require("theme")()
    if x11 then return x11.each(function(text) return text == "" end, on, material) end
    if not WINDOWS then return 0 end
    return each(is_untitled, on, material)
end

---@ffi
--- As SetBlur, for the untitled Steam window on screen whose content is this size, in screen pixels:
--- the theme's chat window over a web page, which has no title either (Steam makes it as a menu's)
---@param width number
---@param height number
---@param on boolean
---@param material string
---@return number
function SetBlurSized(width, height, on, material)
    require("theme")()
    if type(width) ~= "number" or type(height) ~= "number" then return 0 end
    if x11 then
        return x11.each(function(text, w, h, visible)
            return text == "" and visible and math.abs(w - width) <= SIZE_SLACK and math.abs(h - height) <= SIZE_SLACK
        end, on, material)
    end
    if not WINDOWS then return 0 end
    local rect = ffi.new("SEC_RECT")
    local before = user32.SetThreadDpiAwarenessContext(ffi.cast("void*", ffi.cast("intptr_t", PER_MONITOR)))
    local changed = each(function(hwnd, title)
        return is_untitled(hwnd, title)
            and user32.IsWindowVisible(hwnd) ~= 0
            and user32.GetClientRect(hwnd, rect) ~= 0
            and math.abs(rect.right - width) <= SIZE_SLACK
            and math.abs(rect.bottom - height) <= SIZE_SLACK
    end, on, material)
    user32.SetThreadDpiAwarenessContext(before)
    return changed
end

---@ffi
--- For a blurred window about to open a menu, which takes its focus and so its active mark: Windows then
--- fades its backdrop to flat grey until the theme asks again, a flash. Marks it active again within a
--- millisecond or two of losing the mark; whether it was lost before KEEP_MS ran out
---@param title string
---@return boolean
function KeepActive(title)
    require("theme")()
    if not has_backdrops or type(title) ~= "string" or title == "" then return false end
    local text, target = ffi.new("wchar_t[512]"), nil
    -- On screen: each Reload UI leaves the old main window hidden, its title the same
    for _, entry in pairs(blurred) do
        local hwnd = entry.hwnd
        if user32.IsWindowVisible(hwnd) ~= 0 and user32.GetWindowTextW(hwnd, text, 512) > 0 and utf8(text) == title then
            target = hwnd
        end
    end
    if not target then return false end
    local info = ffi.new("SEC_WINDOW_INFO")
    info.size = ffi.sizeof(info)
    local ends, lost = tonumber(kernel32.GetTickCount64()) + KEEP_MS, false
    winmm.timeBeginPeriod(1) -- else Sleep(1) can take 15 ms
    while not lost and user32.GetWindowInfo(target, info) ~= 0 and tonumber(kernel32.GetTickCount64()) < ends do
        lost = info.status == 0
        if lost then mark_active(target) else kernel32.Sleep(1) end
    end
    winmm.timeEndPeriod(1)
    return lost
end

-- Every window still blurred put back, as the plugin unloads
local function clear_all()
    if x11 then x11.each(function() return true end, false) end
    if not WINDOWS then return end
    forget_closed()
    for _, entry in pairs(blurred) do
        if is_steams(entry.hwnd, {}) then clear(entry.hwnd) end
    end
end

return { clear_all = clear_all }
