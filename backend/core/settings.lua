-- Millennium's own settings (config.json), read afresh at every call. They are in Steam's folder on Windows,
-- in ~/.config/millennium on Linux: Millennium tells its plugins where
return function()
    local utils = require("utils")
    local folder = utils.getenv("MILLENNIUM__CONFIG_PATH")
        or require("millennium").steam_path() .. "/millennium/config"
    return require("json").decode(utils.read_file(folder .. "/config.json"))
end
