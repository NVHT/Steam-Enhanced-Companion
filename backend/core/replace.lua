-- Verify the temporary copy beside the destination before replacing a file Steam may be reading.
return function(path, bytes, suffix)
    local fs, utils = require("fs"), require("utils")
    local pending = path .. (suffix or ".se-new")
    if fs.is_symlink(pending) or (suffix and fs.exists(pending)) then return false, "write" end
    local written = utils.write_file(pending, bytes) and utils.read_file(pending) == bytes
    if written and fs.rename(pending, path) then return true end
    fs.remove(pending)
    return false, written and "rename" or "write"
end
