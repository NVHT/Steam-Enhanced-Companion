-- Loaded only when installing. The same RSA/SHA-256 signature (PKCS #1 v1.5) on both platforms.
local ffi = require("ffi")
local M = {}

if ffi.os == "Windows" then
    ffi.cdef[[
        int __stdcall BCryptHash(void *, void *, uint32_t, const char *, uint32_t, void *, uint32_t);
        int __stdcall BCryptImportKeyPair(void *, void *, const wchar_t *, void **, const char *, uint32_t, uint32_t);
        int __stdcall BCryptVerifySignature(void *, void *, const char *, uint32_t, const char *, uint32_t, uint32_t);
        int __stdcall BCryptDestroyKey(void *);
    ]]
    local cng = ffi.load("bcrypt")
    -- Windows 10+ CNG algorithm pseudo-handles, owned by Windows.
    local sha, rsa = ffi.cast("void *", 0x41), ffi.cast("void *", 0xE1)
    local function wide(name)
        local out = ffi.new("wchar_t[?]", #name + 1)
        for i = 1, #name do out[i - 1] = name:byte(i) end
        return out
    end
    local blob, hash = wide("RSAPUBLICBLOB"), wide("SHA256")
    local padding_info = ffi.typeof("struct { const wchar_t *pszAlgId; }")

    function M.sha256(bytes)
        local out = ffi.new("uint8_t[32]")
        assert(cng.BCryptHash(sha, nil, 0, bytes, #bytes, out, 32) == 0)
        return ffi.string(out, 32)
    end

    function M.verify(message, signature, public)
        local digest = M.sha256(message)
        local padding = padding_info(hash)
        local key = ffi.new("void *[1]")
        if cng.BCryptImportKeyPair(rsa, nil, blob, key, public, #public, 0) ~= 0 then return false end
        local status = cng.BCryptVerifySignature(key[0], padding, digest, 32, signature, #signature, 2)
        cng.BCryptDestroyKey(key[0])
        return status == 0
    end
elseif ffi.os == "Linux" then
    ffi.cdef[[
        void *SHA256(const char *, size_t, void *);
        void *d2i_PUBKEY(void **, const char **, long);
        void EVP_PKEY_free(void *);
        void *EVP_MD_CTX_new(void);
        void EVP_MD_CTX_free(void *);
        const void *EVP_sha256(void);
        int EVP_DigestVerifyInit(void *, void **, const void *, void *, void *);
        int EVP_DigestVerify(void *, const char *, size_t, const char *, size_t);
    ]]
    local ok, ssl = pcall(ffi.load, "libcrypto.so.3")
    if not ok then ssl = ffi.load("libcrypto.so.1.1") end

    function M.sha256(bytes)
        local out = ffi.new("uint8_t[32]")
        assert(ssl.SHA256(bytes, #bytes, out) ~= nil)
        return ffi.string(out, 32)
    end

    function M.verify(message, signature, public)
        local cursor = ffi.new("const char *[1]", { public })
        local key = ssl.d2i_PUBKEY(nil, cursor, #public)
        if key == nil then return false end
        local ctx = ssl.EVP_MD_CTX_new()
        local valid = ctx ~= nil and ssl.EVP_DigestVerifyInit(ctx, nil, ssl.EVP_sha256(), nil, key) == 1
            and ssl.EVP_DigestVerify(ctx, signature, #signature, message, #message) == 1
        ssl.EVP_MD_CTX_free(ctx)
        ssl.EVP_PKEY_free(key)
        return valid
    end
else
    error("No signature verifier for this platform.")
end

return M
