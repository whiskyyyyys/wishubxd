-- Shared loader: detects the game, fetches its encrypted hub module, and replaces any previous session.
local REPO = "whiskyyyyys/wishubxd"
-- Cache-buster: executors and CDNs cache identical HttpGet URLs, so every
-- request gets a unique query string (GitHub ignores it and serves the file).
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
local base = "https://raw.githubusercontent.com/" .. REPO .. "/main/"

-- Fetch with fallbacks: Delta and other mobile executors sometimes ship a
-- broken game:HttpGet for cross-domain URLs, while `request` works.
local function fetch(url)
    if type(game.HttpGet) == "function" then
        local ok, res = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(res) == "string" and #res > 0 then
            return res
        end
    end
    if type(request) == "function" then
        local ok, res = pcall(request, { Url = url, Method = "GET" })
        if ok then
            if type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
                return res.Body
            elseif type(res) == "string" and #res > 0 then
                return res
            end
        end
    end
    if type(http_request) == "function" then
        local ok, res = pcall(http_request, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    return nil
end

-- Resolve the current main commit so fresh ciphertext is fetched instead of a CDN-cached branch path.
do
    local http = game:GetService("HttpService")
    local urls = {
        "https://api.github.com/repos/" .. REPO .. "/commits/main?cb=" .. REV,
        "https://api.github.com/repos/" .. REPO .. "/git/ref/heads/main?cb=" .. REV,
    }
    for _, url in ipairs(urls) do
        local resolved = pcall(function()
            local raw = fetch(url)
            if type(raw) ~= "string" then
                return false
            end
            local decoded = http:JSONDecode(raw)
            local sha = type(decoded) == "table" and decoded.sha or nil
            if type(decoded) == "table" and type(decoded.object) == "table" then
                sha = decoded.object.sha or sha
            end
            if type(sha) == "string" and #sha == 40 then
                base = "https://raw.githubusercontent.com/" .. REPO .. "/" .. sha .. "/"
                return true
            end
            return false
        end)
        if resolved then
            break
        end
    end
end

-- Matches all sub-places of multi-place experiences.
local universes = {
    [5750914919] = "fisch",
    [6701277882] = "fishit",
    [9289091799] = "dance",
    [10740316645] = "anime",
    [10776505075] = "buildanai",
    [3647333358] = "evade",
    [6170143659] = "demonology",
    [9501409571] = "cursed",
    [10776692342] = "snipeanimals",
    [4777817887] = "bladeball",
    [5166944221] = "deathball",
    [6739698191] = "violencedistrict",
    [10310616158] = "taleofcultivation",
    [9710094699] = "rpgincremental",
}

-- Place-specific overrides for experiences whose universe ID maps elsewhere.
local places = {
    [133943904733338] = "bunker",
    [112171352246014] = "cidro",
}

local function die(msg)
    warn("[wis] " .. tostring(msg))
    return nil
end

local slug = places[game.PlaceId] or universes[game.GameId] or "universal"

do
    local missing = {}
    local function need(ok, name)
        if not ok then
            missing[#missing + 1] = name
        end
    end
    need(type(getgenv) == "function", "getgenv")
    need(type(loadstring) == "function", "loadstring")
    need(
        type(game.HttpGet) == "function" or type(request) == "function" or type(http_request) == "function",
        "HttpGet/request"
    )
    if slug == "dance" then
        need(type(filtergc) == "function", "filtergc")
        need(type(debug) == "table" and type(debug.getupvalues) == "function", "debug.getupvalues")
    elseif slug == "evade" then
        need(type(debug) == "table" and type(debug.getupvalue) == "function", "debug.getupvalue")
    end
    if #missing > 0 then
        return die("executor missing: " .. table.concat(missing, ", "))
    end
end

local env = getgenv()
env.__WIS = env.__WIS or {}

-- WXD1 payloads: magic (4) | nonce (12) | ChaCha20(key, counter=1, nonce) XOR plaintext.
-- Decrypted in pure Lua (no Luau `buffer` dependency): older Delta builds ship
-- without the buffer library and used to fail here before the game module ran.
local KEY_HEX = "358ef96b4da3e5c06f1fcdb5c725876e7df986f4659f36598f70ee14caa2f0e1"
local MAGIC = "WXD1"
local HEADER = 16
local MASK = 0xFFFFFFFF
local bxor = bit32.bxor
local band = bit32.band
local rotl = bit32.lrotate
local extract = bit32.extract

local function readU32(str, pos)
    local a, b, c, d = string.byte(str, pos, pos + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

local function quarterRound(w, a, b, c, d)
    local wa, wb, wc, wd = w[a], w[b], w[c], w[d]
    wa = band(wa + wb, MASK)
    wd = rotl(bxor(wd, wa), 16)
    wc = band(wc + wd, MASK)
    wb = rotl(bxor(wb, wc), 12)
    wa = band(wa + wb, MASK)
    wd = rotl(bxor(wd, wa), 8)
    wc = band(wc + wd, MASK)
    wb = rotl(bxor(wb, wc), 7)
    w[a], w[b], w[c], w[d] = wa, wb, wc, wd
end

local function chachaBlock(k, n0, n1, n2, counter)
    local w = {
        0x61707865, 0x3320646E, 0x79622D32, 0x6B206574,
        k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8],
        counter, n0, n1, n2,
    }
    local s = {
        w[1], w[2], w[3], w[4], w[5], w[6], w[7], w[8],
        w[9], w[10], w[11], w[12], w[13], w[14], w[15], w[16],
    }
    for _ = 1, 10 do
        quarterRound(w, 1, 5, 9, 13)
        quarterRound(w, 2, 6, 10, 14)
        quarterRound(w, 3, 7, 11, 15)
        quarterRound(w, 4, 8, 12, 16)
        quarterRound(w, 1, 6, 11, 16)
        quarterRound(w, 2, 7, 12, 13)
        quarterRound(w, 3, 8, 9, 14)
        quarterRound(w, 4, 5, 10, 15)
    end
    local bytes = {}
    for i = 1, 16 do
        local v = band(w[i] + s[i], MASK)
        local o = (i - 1) * 4
        bytes[o + 1] = extract(v, 0, 8)
        bytes[o + 2] = extract(v, 8, 8)
        bytes[o + 3] = extract(v, 16, 8)
        bytes[o + 4] = extract(v, 24, 8)
    end
    return string.char(table.unpack(bytes))
end

local kWords = {}
do
    local raw = KEY_HEX:gsub("..", function(h)
        return string.char(tonumber(h, 16))
    end)
    for i = 1, 8 do
        kWords[i] = readU32(raw, (i - 1) * 4 + 1)
    end
end

local function decrypt(blob)
    local total = #blob
    if total < HEADER or string.sub(blob, 1, 4) ~= MAGIC then
        error("wis: invalid payload header", 0)
    end
    local n0 = readU32(blob, 5)
    local n1 = readU32(blob, 9)
    local n2 = readU32(blob, 13)
    local bodyLen = total - HEADER
    local out = {}
    local counter = 1
    local pos = 0
    while pos < bodyLen do
        local ks = chachaBlock(kWords, n0, n1, n2, counter)
        local take = math.min(64, bodyLen - pos)
        local chars = {}
        local inBase = HEADER + pos + 1
        for j = 1, take do
            chars[j] = string.char(bxor(string.byte(blob, inBase + j - 1), string.byte(ks, j)))
        end
        out[#out + 1] = table.concat(chars)
        pos += take
        counter += 1
    end
    return table.concat(out)
end

local function compile(path)
    local blob = fetch(base .. path .. "?cb=" .. REV)
    if type(blob) ~= "string" or #blob < HEADER then
        return nil, path .. ": download failed: " .. tostring(blob)
    end
    local okDec, body = pcall(decrypt, blob)
    if not okDec or type(body) ~= "string" or #body < 64 then
        return nil, path .. ": decrypt failed: " .. tostring(body)
    end
    local okLoad, chunkOrErr = pcall(loadstring, body, "=" .. path)
    if not okLoad or type(chunkOrErr) ~= "function" then
        return nil, path .. ": compile failed: " .. tostring(chunkOrErr)
    end
    return chunkOrErr
end

local chunk, err = compile("games/" .. slug .. ".enc")
if not chunk then
    env.__WIS_ERR = err
    return die(err)
end

-- UI is optional. A UI compile/init failure must never stop the game module.
local library = nil
local uiErr = nil
do
    local buildUI, why = compile("ui/lib.enc")
    if not buildUI then
        uiErr = why
    else
        local okUI, lib = pcall(buildUI)
        if okUI and type(lib) == "table" and lib.version == 2 and type(lib.new) == "function" then
            library = lib
        else
            uiErr = "UI initialization failed: " .. tostring(lib)
        end
    end
end

if slug == "evade" or slug == "universal" then
    local avatar, why = compile("ui/avatar.enc")
    if not avatar then
        return die(why)
    end
    env.WIS_AVATAR = avatar()
end
if slug == "universal" then
    local larp, why = compile("ui/larp.enc")
    if not larp then
        return die(why)
    end
    env.WIS_LARP = larp()
end

local prev = env.__WIS[slug]
if prev and type(prev.unload) == "function" then
    pcall(prev.unload)
end

local trace = (type(debug) == "table" and type(debug.traceback) == "function") and debug.traceback or tostring

local function run(chunkFn, headless)
    local savedHeadless = env.BBAP_HEADLESS
    local savedGui = env.WIS_GUI
    if headless then
        env.BBAP_HEADLESS = true
        env.WIS_GUI = nil
    else
        env.WIS_GUI = library
    end
    local ok, result = xpcall(chunkFn, trace)
    if not ok then
        env.WIS_GUI = savedGui
        env.BBAP_HEADLESS = savedHeadless
        return false, result
    end
    if headless then
        env.BBAP_HEADLESS = savedHeadless
    end
    return true, result
end

local ok, result = run(chunk, false)
if not ok then
    local firstErr = tostring(result)
    -- Retry headless when the failure came from UI construction or a
    -- UI-only executor API, so the parry engine still comes online.
    local ok2, result2 = run(chunk, true)
    if not ok2 then
        env.BBAP_LOAD_ERR = firstErr .. " | headless retry: " .. tostring(result2)
        env.__WIS_ERR = env.BBAP_LOAD_ERR
        return die("runtime: " .. env.BBAP_LOAD_ERR)
    end
    env.BBAP_LOAD_ERR = nil
    warn("[wis] UI path failed in this executor (" .. firstErr:sub(1, 160) .. "); running headless.")
    result = result2
else
    env.BBAP_LOAD_ERR = nil
end
if uiErr and library == nil then
    warn("[wis] UI skipped: " .. tostring(uiErr):sub(1, 160))
end

local handle = {
    slug = slug,
    version = type(result) == "table" and result.version or tostring(result),
}

function handle.unload()
    if type(result) == "table" and type(result.unload) == "function" then
        pcall(result.unload)
    end
    if env.__WIS and env.__WIS[slug] == handle then
        env.__WIS[slug] = nil
    end
end

env.__WIS[slug] = handle
return handle
