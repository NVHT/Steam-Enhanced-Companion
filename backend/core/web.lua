-- What the files that read a website share
local M = {}

function M.encode(text)
    return (text:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
end

function M.get(url, headers, follow_redirects)
    return require("http").get(url, {
        headers = headers,
        follow_redirects = follow_redirects,
        -- Short: Millennium holds the answers of the plugin's other calls until this one is in
        timeout = 8,
    })
end

return M
