-- The blur on Linux (backend/x11_blur.lua), on a faked X server with real reply structs. Run from the
-- plugin's folder: luajit test/x11_blur.lua
package.path = "backend/?.lua;" .. package.path
package.loaded.theme = function() end
local ffi = require("ffi")

local BLUR, NET_NAME, WM_CHECK, ROOT, WM = 300, 301, 302, 1, 9
local manager -- the name the window manager gives itself
local kwin, open, freed, replies = true, 0, 0, 0
local windows, closing
local function fresh()
    closing = nil
    windows = {
        [ROOT] = { children = { 2, 4, 5, 6, 7 } },
        [2] = { children = { 3 } }, -- the window manager's frame
        [3] = { class = "steamwebhelper\0steam\0", title = "Steam", depth = 32, width = 800, height = 600 },
        [4] = { class = "steamwebhelper\0steam\0", title = "Settings", depth = 24, width = 500, height = 400 },
        [5] = { class = "steamwebhelper\0steam\0", depth = 32, width = 540, height = 780 },
        [6] = { class = "steam_app_730\0steam_app_730\0", title = "Steam", depth = 32, width = 9, height = 9 },
        [7] = { class = "steamwebhelper\0steam\0", depth = 32, width = 540, height = 780, hidden = true },
    }
end

local held = {} -- what the replies point at, kept from the collector
local function reply(kind, fields)
    replies = replies + 1
    local value = ffi.new(kind .. "[1]")
    for key, field in pairs(fields) do value[0][key] = field end
    held[#held + 1] = value
    return ffi.cast(kind .. "*", value)
end
local function cookie(answer) return answer or false end
local function answered(_, answer) return answer or nil end
local texts = {}
local X = {
    xcb_connect = function() open = open + 1 return 1 end,
    xcb_disconnect = function() open = open - 1 end,
    xcb_connection_has_error = function() return 0 end,
    xcb_get_setup = function() end,
    xcb_setup_roots_iterator = function() return { data = { root = ROOT } } end,
    xcb_intern_atom = function(_, _, _, name)
        return reply("SEC_ATOM", { atom = name == "_NET_WM_NAME" and NET_NAME or name == "_NET_SUPPORTING_WM_CHECK" and WM_CHECK or BLUR })
    end,
    xcb_get_property = function(_, _, id, name)
        local window = windows[id]
        local text
        if name == BLUR then text = id == ROOT and kwin and "\0"
        elseif name == WM_CHECK then text = manager and "\9\0\0\0"
        elseif id == WM then text = manager
        elseif name == NET_NAME then text = window.title
        elseif name == 67 then text = window.class end
        if not text then return reply("SEC_PROPERTY", {}) end
        local answer = reply("SEC_PROPERTY", { type = 31, format = 8, value_len = #text })
        texts[tostring(answer)] = text
        return answer
    end,
    xcb_get_property_value = function(answer) return texts[tostring(answer)] end,
    xcb_query_tree = function(_, id)
        local children = windows[id].children or {}
        local answer = reply("SEC_TREE", { children_len = #children })
        texts[tostring(answer)] = ffi.new("uint32_t[?]", #children + 1, children)
        return answer
    end,
    xcb_query_tree_children = function(answer) return texts[tostring(answer)] end,
    xcb_get_geometry = function(_, id)
        local window = windows[id]
        return cookie(id ~= closing and reply("SEC_GEOMETRY", { depth = window.depth, width = window.width, height = window.height }))
    end,
    xcb_get_window_attributes = function(_, id) return reply("SEC_ATTRIBUTES", { map_state = windows[id].hidden and 0 or 2 }) end,
    xcb_change_property_checked = function(_, _, id, name, kind, format, length, data)
        assert(name == BLUR and kind == 6 and format == 32 and length == 1 and data[0] == 0)
        windows[id].blur = true
        return {} -- a cookie, as libxcb
    end,
    xcb_delete_property_checked = function(_, id, name) assert(name == BLUR) windows[id].blur = nil end,
    xcb_request_check = function() end,
}
for _, name in ipairs({ "intern_atom", "get_property", "query_tree", "get_geometry", "get_window_attributes" }) do
    X["xcb_" .. name .. "_reply"] = answered
end
ffi.os = "Linux"
ffi.load = function(name) assert(name == "libxcb.so.1") return X end
ffi.C = { free = function() freed = freed + 1 end }

local function blurred()
    local ids = {}
    for id = 1, 7 do if windows[id].blur then ids[#ids + 1] = id end end
    return table.concat(ids, ",")
end

fresh()
local blur = require("window_blur")
-- libxcb's own layouts (xproto.h)
assert(ffi.offsetof("SEC_ATOM", "atom") == 8 and ffi.offsetof("SEC_PROPERTY", "value_len") == 16)
assert(ffi.offsetof("SEC_TREE", "children_len") == 16 and ffi.offsetof("SEC_GEOMETRY", "width") == 16)
assert(ffi.offsetof("SEC_ATTRIBUTES", "map_state") == 26)

assert(Version() == "1" and HasBackdrops() == false)
-- Inside its frame, and never a game's window of the same title
assert(SetBlur("Steam", true, "mica") == 1 and blurred() == "3")
assert(SetBlur("Settings", true, "acrylic") == 0 and blurred() == "3") -- no alpha: stays solid
assert(SetBlurSized(541, 779, true, "acrylic") == 1 and blurred() == "3,5")
assert(SetBlurSized(541, 700, false, "") == 0 and SetBlurSized(nil, 780, true, "") == 0 and SetBlur("", true, "") == 0)
assert(SetBlurUntitled(true, "acrylic") == 2 and blurred() == "3,5,7")
assert(SetBlur("Steam", false, "") == 1 and blurred() == "5,7")
blur.clear_all()
assert(blurred() == "")
closing = 5 -- closes between the search and the ask
assert(SetBlurUntitled(true, "acrylic") == 1 and blurred() == "7")

-- Translucent on KDE: found, and KWin's blur taken off
fresh()
assert(SetBlur("Steam", true, "acrylic") == 1 and blurred() == "3")
assert(SetBlur("Steam", true, "translucent") == 1 and blurred() == "")

-- Another desktop, or KWin's Blur effect off
fresh()
kwin, manager = false, "KWin"
assert(Version() == "")
-- Hyprland blurs by itself: the windows are counted, by the same rules, and nothing is set on them
manager = "Hyprland :D"
assert(Version() == "1" and SetBlur("Steam", true, "acrylic") == 1 and SetBlur("Settings", true, "acrylic") == 0)
assert(SetBlur("Steam", false, "") == 1 and blurred() == "")
manager = "GNOME Shell"
assert(Version() == "" and SetBlur("Steam", true, "acrylic") == 0)
-- Translucent needs no blur: the windows are counted on any desktop, by the same rules
assert(CanSeeThrough() == true and SetBlur("Steam", true, "translucent") == 1 and SetBlur("Settings", true, "translucent") == 0)
assert(SetBlurUntitled(true, "translucent") == 2 and SetBlurSized(540, 780, true, "translucent") == 1 and blurred() == "")
manager = nil
assert(Version() == "" and SetBlur("Steam", true, "acrylic") == 0 and blurred() == "")
collectgarbage() collectgarbage()
assert(open == 0 and freed == replies, "connections or replies left")

-- No libxcb at all
package.loaded.window_blur, package.loaded.x11_blur = nil, nil
ffi.cdef = function() end -- its types are declared once a process
ffi.load = function() error("libxcb.so.1: cannot open shared object file") end
require("window_blur").clear_all()
assert(Version() == "" and SetBlur("Steam", true, "acrylic") == 0)
assert(CanSeeThrough() == false and SetBlur("Steam", true, "translucent") == 0)
print("Linux blur checks passed")
