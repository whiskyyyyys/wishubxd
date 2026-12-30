-- Shared loader: detects the game, fetches its encrypted hub module, and replaces any previous session.
local REPO = "whiskyyyyys/wishubxd"
-- Cache-buster: executors and CDNs cache identical HttpGet URLs, so every
-- request gets a unique query string (GitHub ignores it and serves the file).
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
local base = "https://raw.githubusercontent.com/" .. REPO .. "/main/"

-- Resolve the current main commit so fresh ciphertext is fetched instead of a CDN-cached branch path.
do
    local http = game:GetService("HttpService")
    local urls = {
        "https://api.github.com/repos/" .. REPO .. "/commits/main?cb=" .. REV,
        "https://api.github.com/repos/" .. REPO .. "/git/ref/heads/main?cb=" .. REV,
    }
    for _, url in ipairs(urls) do
        local resolved = pcall(function()
            local decoded = http:JSONDecode(game:HttpGet(url))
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
    need(type(game.HttpGet) == "function", "HttpGet")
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
local KEY_HEX = "358ef96b4da3e5c06f1fcdb5c725876e7df986f4659f36598f70ee14caa2f0e1"
local MAGIC = "WXD1"
local HEADER = 16
local MASK = 0xFFFFFFFF
local bxor = bit32.bxor
local band = bit32.band
local rotl = bit32.lrotate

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

local function chachaBlock(k, n0, n1, n2, counter, out)
    local w = {
        0x61707865, 0x3320646E, 0x79622D32, 0x6B206574,
        k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8],
        counter, n0, n1, n2,
    }
    local s = table.clone(w)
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
    for i = 1, 16 do
        buffer.writeu32(out, (i - 1) * 4, band(w[i] + s[i], MASK))
    end
end

local function decrypt(blob)
    local total = buffer.len(blob)
    if total < HEADER or buffer.readstring(blob, 0, 4) ~= MAGIC then
        error("wis: invalid payload header", 0)
    end
    local keyBuf = buffer.create(32)
    for i = 0, 31 do
        buffer.writeu8(keyBuf, i, tonumber(string.sub(KEY_HEX, i * 2 + 1, i * 2 + 2), 16))
    end
    local k = table.create(8)
    for i = 1, 8 do
        k[i] = buffer.readu32(keyBuf, (i - 1) * 4)
    end
    local n0 = buffer.readu32(blob, 4)
    local n1 = buffer.readu32(blob, 8)
    local n2 = buffer.readu32(blob, 12)
    local bodyLen = total - HEADER
    local out = buffer.create(bodyLen)
    local ks = buffer.create(64)
    local counter = 1
    local pos = 0
    while pos + 64 <= bodyLen do
        chachaBlock(k, n0, n1, n2, counter, ks)
        local inOff = HEADER + pos
        for j = 0, 15 do
            local off = j * 4
            buffer.writeu32(
                out,
                pos + off,
                bxor(buffer.readu32(blob, inOff + off), buffer.readu32(ks, off))
            )
        end
        pos += 64
        counter += 1
    end
    if pos < bodyLen then
        chachaBlock(k, n0, n1, n2, counter, ks)
        local inOff = HEADER + pos
        for j = 0, bodyLen - pos - 1 do
            buffer.writeu8(out, pos + j, bxor(buffer.readu8(blob, inOff + j), buffer.readu8(ks, j)))
        end
    end
    return buffer.tostring(out)
end

local function compile(path)
    local ok, blob = pcall(function()
        return game:HttpGet(base .. path .. "?cb=" .. REV)
    end)
    if not ok or type(blob) ~= "string" or #blob < HEADER then
        return nil, path .. ": download failed: " .. tostring(blob)
    end
    local okDec, body = pcall(function()
        return decrypt(buffer.fromstring(blob))
    end)
    if not okDec or type(body) ~= "string" or #body < 64 then
        return nil, path .. ": decrypt failed: " .. tostring(body)
    end
    return loadstring(body, "=" .. path)
end

local chunk, err = compile("games/" .. slug .. ".enc")
if not chunk then
    return die(err)
end
local buildUI, uiErr = compile("ui/lib.enc")
if not buildUI then
    return die(uiErr)
end
local ready, library = pcall(buildUI)
if not ready or type(library) ~= "table" or library.version ~= 2 or type(library.new) ~= "function" then
    return die("UI initialization failed: " .. tostring(library))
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
env.WIS_GUI = library

local ok, result = xpcall(chunk, debug.traceback)
if not ok then
    return die("runtime: " .. tostring(result))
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
