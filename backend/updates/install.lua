local fs, utils = require("fs"), require("utils")
local release = require("updates.release")
local replace = require("core.replace")
local connected = require("core.theme").connected

-- Only called for the exact version offered to the user. Recheck in case a release was withdrawn.
return function(version, desktop)
    local folder = utils.getenv("MILLENNIUM__PLUGINS_PATH")
    if not folder or folder == "" or fs.is_symlink(folder) or not fs.is_directory(folder) then return "package" end
    local path = folder .. "/" .. release.filename
    local original = release.package_bytes(path)
    if not original then return "package" end
    if not release.unchanged() then return "changed" end
    local next_release = release.latest()
    if next_release.state ~= "available" or next_release.latest ~= version then return "changed" end
    local verified, valid = pcall(release.verify, next_release)
    if not verified or not valid then return "signature" end

    if not connected(desktop) then return "window" end
    local temp = path .. "." .. utils.uuid() .. ".download"
    if fs.exists(temp) or fs.is_symlink(temp) then return "package" end
    local ok, bytes = pcall(release.download, next_release, temp)
    fs.remove(temp)
    if not ok or not bytes then return "download" end

    -- Neither the backup nor the temporary copy ends in .star. Millennium scans every .star at startup.
    if not connected(desktop) then return "window" end
    local backup = path .. ".previous"
    if fs.is_symlink(backup) or (fs.exists(backup) and not fs.is_file(backup)) then return "backup" end
    if release.package_bytes(path, #original) ~= original then return "changed" end
    local suffix = "." .. utils.uuid()
    if not replace(backup, original, suffix) then return "backup" end
    if not replace(path, bytes, suffix) then return "replace" end
    -- Return to the theme first. Millennium can then reload this backend on the user's request.
end
