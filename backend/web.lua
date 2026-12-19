-- What the files that read a website share
local M = {}

function M.encode(text)
    return (text:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
end

-- Returns { ok = true, body } or { ok = false, status }
function M.get(label, url, headers)
    local response, err = require("http").get(url, {
        headers = headers,
        -- Short: Millennium holds the answers of the plugin's other calls until this one is in
        timeout = 8,
    })
    if not response or response.status ~= 200 then
        require("logger"):warn(label .. ": " .. (response and ("HTTP " .. response.status) or tostring(err)))
        return { ok = false, status = response and response.status or 0 }
    end
    return { ok = true, body = response.body }
end

return M
