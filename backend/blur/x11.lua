--[[
The blur on Linux, for blur/api.lua. Steam's windows are X11's, through XWayland on Wayland. Two desktops blur
them, and on any other they stay solid unless Translucent is the material:
- KDE Plasma: a window asks KWin for it with a property. KWin says it can by putting the same property on the
  root window, and takes it off with its Blur effect.
- Hyprland blurs every see-through window itself: nothing to ask for, the windows are only counted. It is known
  by its window manager's name. Whether its own blur setting is on can't be read from here.

Translucent asks for no blur, on any desktop: the windows are counted, and KWin's property taken off. What blurs them
then, if anything, is the user's own (GNOME's Blur my Shell), and can't be told from here.

Only a window with an alpha channel can show what's behind it: any other is left out of the count. Steam's all
have one, even drawn solid: the theme knows which it made see-through (client/shared/window-blur.js). Through libxcb, not Xlib: Xlib ends the process on a window closed meanwhile.
]]
local ffi = require("ffi")

ffi.cdef [[
    typedef struct { unsigned int sequence; } SEC_COOKIE;
    typedef struct { uint32_t root; } SEC_SCREEN;
    typedef struct { SEC_SCREEN* data; int rem; int index; } SEC_SCREENS;
    typedef struct { uint8_t response, pad; uint16_t sequence; uint32_t length, atom; } SEC_ATOM;
    typedef struct { uint8_t response, format; uint16_t sequence; uint32_t length, type, bytes_after, value_len; } SEC_PROPERTY;
    typedef struct { uint8_t response, pad; uint16_t sequence; uint32_t length, root, parent; uint16_t children_len; } SEC_TREE;
    typedef struct { uint8_t response, depth; uint16_t sequence; uint32_t length, root; int16_t x, y; uint16_t width, height; } SEC_GEOMETRY;
    typedef struct { uint8_t response, backing; uint16_t sequence; uint32_t length, visual; uint16_t kind; uint8_t bit_gravity, win_gravity;
        uint32_t planes, pixel; uint8_t save_under, map_installed, map_state; } SEC_ATTRIBUTES;
    void free(void* memory);
    void* xcb_connect(const char* display, int* screen);
    int xcb_connection_has_error(void* connection);
    void xcb_disconnect(void* connection);
    const void* xcb_get_setup(void* connection);
    SEC_SCREENS xcb_setup_roots_iterator(const void* setup);
    SEC_COOKIE xcb_intern_atom(void* connection, uint8_t only_if_exists, uint16_t length, const char* name);
    SEC_ATOM* xcb_intern_atom_reply(void* connection, SEC_COOKIE cookie, void** failed);
    SEC_COOKIE xcb_get_property(void* connection, uint8_t remove, uint32_t window, uint32_t property, uint32_t type, uint32_t offset, uint32_t length);
    SEC_PROPERTY* xcb_get_property_reply(void* connection, SEC_COOKIE cookie, void** failed);
    void* xcb_get_property_value(const SEC_PROPERTY* reply);
    SEC_COOKIE xcb_query_tree(void* connection, uint32_t window);
    SEC_TREE* xcb_query_tree_reply(void* connection, SEC_COOKIE cookie, void** failed);
    uint32_t* xcb_query_tree_children(const SEC_TREE* reply);
    SEC_COOKIE xcb_get_geometry(void* connection, uint32_t drawable);
    SEC_GEOMETRY* xcb_get_geometry_reply(void* connection, SEC_COOKIE cookie, void** failed);
    SEC_COOKIE xcb_get_window_attributes(void* connection, uint32_t window);
    SEC_ATTRIBUTES* xcb_get_window_attributes_reply(void* connection, SEC_COOKIE cookie, void** failed);
    SEC_COOKIE xcb_change_property_checked(void* connection, uint8_t mode, uint32_t window, uint32_t property, uint32_t type, uint8_t format, uint32_t length, const void* data);
    SEC_COOKIE xcb_delete_property_checked(void* connection, uint32_t window, uint32_t property);
    void* xcb_request_check(void* connection, SEC_COOKIE cookie);
]]

local BLUR = "_KDE_NET_WM_BLUR_BEHIND_REGION"
local HYPRLAND = "^Hyprland"
local CARDINAL, WM_NAME, WM_CLASS = 6, 39, 67 -- X11's own atoms
local ALPHA_DEPTH = 32
local VIEWABLE = 2 -- XCB_MAP_STATE_VIEWABLE
local TEXT_LONGS = 256 -- a property is read in 4-byte units
-- A window manager's frames stand between the root and a program's own window
local LEVELS = 3
-- Exact: a game's window is steam_app_<id>
local CLASSES = { steam = true, steamwebhelper = true }

local loaded, xcb = pcall(ffi.load, "libxcb.so.1")

-- A reply is ours to free; nil when the window has closed meanwhile
local function kept(reply)
    if reply == nil then return nil end
    return ffi.gc(reply, ffi.C.free)
end

local function atom(x, name)
    local reply = kept(xcb.xcb_intern_atom_reply(x, xcb.xcb_intern_atom(x, 1, #name, name), nil))
    return reply and reply.atom or 0
end

local function property(x, window, name)
    local reply = kept(xcb.xcb_get_property_reply(x, xcb.xcb_get_property(x, 0, window, name, 0, 0, TEXT_LONGS), nil))
    if not reply or reply.type == 0 then return nil end
    return ffi.string(xcb.xcb_get_property_value(reply), reply.value_len * reply.format / 8)
end

local function is_steams(class)
    for part in class:gmatch("%Z+") do
        if CLASSES[part] then return true end
    end
    return false
end

-- Steam's windows under `window`, into `list`
local function collect(x, window, level, list)
    local tree = kept(xcb.xcb_query_tree_reply(x, xcb.xcb_query_tree(x, window), nil))
    if not tree then return end
    local children = xcb.xcb_query_tree_children(tree)
    for i = 0, tree.children_len - 1 do
        local class = property(x, children[i], WM_CLASS)
        if class then
            if is_steams(class) then list[#list + 1] = children[i] end
        elseif level < LEVELS then
            collect(x, children[i], level + 1, list)
        end
    end
end

local function is_hyprland(x, root)
    local check = property(x, root, atom(x, "_NET_SUPPORTING_WM_CHECK"))
    if not check or #check ~= 4 then return false end
    local name = property(x, ffi.cast("const uint32_t*", check)[0], atom(x, "_NET_WM_NAME"))
    return name ~= nil and name:find(HYPRLAND) ~= nil
end

-- Runs fn(connection, root, blur atom) where the desktop blurs, or on any with `any_desktop`, else returns `otherwise`;
-- the atom is nil where there's nothing to ask for. A connection a call: a property stays when its writer goes, and
-- KWin or its effect can come and go
local function with_blur(otherwise, any_desktop, fn)
    if not loaded then return otherwise end
    local x = xcb.xcb_connect(nil, nil)
    local ok, result = true, otherwise
    if xcb.xcb_connection_has_error(x) == 0 then
        ok, result = pcall(function()
            local root = xcb.xcb_setup_roots_iterator(xcb.xcb_get_setup(x)).data.root
            local blur = atom(x, BLUR)
            if blur ~= 0 and (any_desktop or property(x, root, blur)) then return fn(x, root, blur) end
            if any_desktop or is_hyprland(x, root) then return fn(x, root) end
            return otherwise
        end)
    end
    xcb.xcb_disconnect(x)
    if not ok then error(result, 0) end
    return result
end

local M = {}

-- Whether the desktop blurs or, with `any_desktop`, whether there is an X server at all
function M.available(any_desktop)
    return with_blur(false, any_desktop, function() return true end)
end

-- An empty title selects menus. Only cleanup passes nil to select every Steam window.
function M.apply(title, on, material, matches_size)
    local unblurred = on and material == "translucent"
    return with_blur(0, unblurred, function(x, root, blur)
        local list, changed, net_name = {}, 0, atom(x, "_NET_WM_NAME")
        collect(x, root, 1, list)
        for _, window in ipairs(list) do
            local shape = kept(xcb.xcb_get_geometry_reply(x, xcb.xcb_get_geometry(x, window), nil))
            local state = kept(xcb.xcb_get_window_attributes_reply(x, xcb.xcb_get_window_attributes(x, window), nil))
            local text = net_name ~= 0 and property(x, window, net_name) or property(x, window, WM_NAME) or ""
            if shape and state and (not on or shape.depth == ALPHA_DEPTH)
                and (not title or title == text)
                and (not matches_size or state.map_state == VIEWABLE and matches_size(shape.width, shape.height)) then
                -- One 0 is the whole window, at any size
                local failed = blur and xcb.xcb_request_check(x, on and not unblurred
                    and xcb.xcb_change_property_checked(x, 0, window, blur, CARDINAL, 32, 1, ffi.new("uint32_t[1]"))
                    or xcb.xcb_delete_property_checked(x, window, blur))
                if not blur or failed == nil then changed = changed + 1 else ffi.C.free(failed) end
            end
        end
        return changed
    end)
end

function M.clear_all()
    M.apply(nil, false)
end

return M
