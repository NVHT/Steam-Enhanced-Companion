-- GitHub supplies the file size and digest. The publisher signs both, the plugin ID and the version.
local millennium, http = require("millennium"), require("http")
local utils, fs = require("utils"), require("fs")
local id, repo = "steam-enhanced-companion", "NVHT/Steam-Enhanced-Companion"
local filename = id .. ".star"
local download_url = "https://github.com/" .. repo .. "/releases/download/v%s/" .. filename
local M = { filename = filename }

local function stable(version)
    return type(version) == "string" and #version <= 24 and version:match("^%d+%.%d+%.%d+$")
        and not ("." .. version):find("%.0%d")
end

-- Starlight reads assets from disk. Remember the original value for the lifetime of this backend.
local function read_manifest()
    return millennium.assets.read("millennium.toml")
end
local ok, manifest = pcall(read_manifest)
local running = ok and manifest and manifest:match('\nversion%s*=%s*"([^"]+)"')
if stable(running) then M.version = running end

-- A malformed tag or an unknown comparison result must invalidate even a cached offer.
function M.is_newer(version)
    assert(stable(version))
    local order = millennium.cmp_version(version, M.version)
    assert(order == -1 or order == 0 or order == 1)
    return order == 1
end

-- A manual installation may already be waiting for restart, even before the user clicks Update.
function M.unchanged()
    local readable, disk = pcall(read_manifest)
    return readable and disk == manifest
end

local function options(timeout, redirects)
    return { user_agent = id, timeout = timeout, verify_ssl = true, follow_redirects = redirects }
end

local function get(url, redirects)
    local response = http.get(url, options(4, redirects))
    assert(response and response.status == 200)
    return response.body
end

local function valid_size(size)
    return type(size) == "number" and size > 0 and size <= 16 * 1024 * 1024 and size % 1 == 0
end

local function publisher_key()
    return require("updates.publisher")[require("ffi").os]
end

function M.latest()
    assert(M.version)
    local release = require("json").decode(get("https://api.github.com/repos/" .. repo .. "/releases/latest", false))
    assert(release.draft == false and release.prerelease == false)
    local version = release.tag_name:match("^v(.+)$")
    if not M.is_newer(version) then return { state = "current", latest = version } end

    local star, signature
    for _, asset in ipairs(release.assets) do
        if asset.state == "uploaded" then
            if asset.name == filename then star = asset end
            if asset.name == filename .. ".sig" then signature = asset end
        end
    end
    local package_url = download_url:format(version)
    assert(star and star.browser_download_url == package_url and valid_size(star.size))
    local digest = type(star.digest) == "string" and star.digest:match("^sha256:([a-f0-9]+)$")
    if not (publisher_key() and digest and #digest == 64 and signature and signature.size == 512
        and signature.browser_download_url == package_url .. ".sig") then
        return { state = "manual", latest = version }
    end
    return { state = "available", latest = version, size = star.size, digest = digest }
end

function M.verify(release)
    local crypto = require("updates.crypto")
    local public = publisher_key()
    local signature = get(download_url:format(release.latest) .. ".sig", true)
    if #signature ~= 512 or signature:find("[^A-Za-z0-9+/]") then return false end
    local message = table.concat({ id, release.latest, tostring(release.size), release.digest, "" }, "\n")
    return crypto.verify(message, utils.base64_decode(signature), utils.base64_decode(public))
end

function M.package_bytes(path, expected_size)
    if fs.is_symlink(path) or not fs.is_file(path) then return end
    local size = fs.file_size(path)
    if not valid_size(size) or (expected_size and size ~= expected_size) then return end
    local bytes = utils.read_file(path)
    if bytes and #bytes == size then return bytes end
end

-- http.get truncates binary data at NUL. A failed http.download can still leave a partial file.
function M.download(release, path)
    local response = http.download(download_url:format(release.latest), path, options(15, true))
    if not response or not response.success or response.status ~= 200 or response.bytes_written ~= release.size then return end
    local bytes = M.package_bytes(path, release.size)
    if bytes and utils.hex_encode(require("updates.crypto").sha256(bytes)) == release.digest then
        return bytes
    end
end

return M
