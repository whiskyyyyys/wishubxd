-- Shared loader: detects the game, fetches its encrypted hub module, and replaces any previous session.
local REPO = "whiskyyyyys/wishubxd"
-- Cache-buster: executors and CDNs cache identical HttpGet URLs, so every
-- request gets a unique query string (GitHub ignores it and serves the file).
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
local base = "https://raw.githubusercontent.com/" .. REPO .. "/main/"

-- Shared env across executors: getgenv is UNC, but sandboxed clients may only expose getfenv.
local function sharedEnv()
    if type(getgenv) == "function" then
        local ok, e = pcall(getgenv)
        if ok and type(e) == "table" then
            return e
        end
    end
    if type(getfenv) == "function" then
        local ok, e = pcall(getfenv)
        if ok and type(e) == "table" then
            return e
        end
    end
    return _G
end

-- On-screen error/toast reporter. Mobile executors hide the console, so failure
-- reasons must be readable in-game. Also stored in the shared env for tooling.
local function report(msg)
    local text = "[wis] " .. tostring(msg)
    pcall(warn, text)
    local env = sharedEnv()
    env.__WIS_ERR = tostring(msg)
    pcall(function()
        local plr = game:GetService("Players").LocalPlayer
        if not plr then
            return
        end
        local parent = (type(gethui) == "function" and gethui and gethui()) or plr:FindFirstChildOfClass("PlayerGui")
        if not parent then
            return
        end
        local old = parent:FindFirstChild("WIS_LOAD_ERROR")
        if old then
            old:Destroy()
        end
        local gui = Instance.new("ScreenGui")
        gui.Name = "WIS_LOAD_ERROR"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 2147483000
        gui.Parent = parent
        local box = Instance.new("Frame")
        box.AnchorPoint = Vector2.new(0.5, 1)
        box.Position = UDim2.new(0.5, 0, 1, -24)
        box.Size = UDim2.new(1, -24, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        box.BackgroundTransparency = 0.05
        box.BorderSizePixel = 0
        box.Active = true
        box.Draggable = true
        box.Parent = gui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = box
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.PaddingTop = UDim.new(0, 10)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.Parent = box
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 0)
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.Code
        label.TextSize = 14
        label.TextColor3 = Color3.fromRGB(255, 120, 120)
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = "WIS load error:\n" .. tostring(msg):sub(1, 600)
        label.Parent = box
        local close = Instance.new("TextButton")
        close.AnchorPoint = Vector2.new(1, 0)
        close.Position = UDim2.new(1, 0, 0, -2)
        close.Size = UDim2.fromOffset(28, 24)
        close.BackgroundTransparency = 1
        close.Font = Enum.Font.SourceSansBold
        close.TextSize = 18
        close.TextColor3 = Color3.fromRGB(200, 200, 200)
        close.Text = "x"
        close.Parent = box
        close.Activated:Connect(function()
            gui:Destroy()
        end)
        local copy = Instance.new("TextButton")
        copy.AnchorPoint = Vector2.new(1, 0)
        copy.Position = UDim2.new(1, -34, 0, -2)
        copy.Size = UDim2.fromOffset(44, 24)
        copy.BackgroundTransparency = 1
        copy.Font = Enum.Font.SourceSansBold
        copy.TextSize = 13
        copy.TextColor3 = Color3.fromRGB(140, 200, 255)
        copy.Text = "Copy"
        copy.Parent = box
        copy.Activated:Connect(function()
            if type(setclipboard) == "function" then
                pcall(setclipboard, text)
                copy.Text = "OK"
            end
        end)
    end)
    return nil
end

local function getGlobal(name)
    local ok, v = pcall(function()
        return (getfenv and getfenv() or _G)[name]
    end)
    if ok then
        return v
    end
    return nil
end

-- Raw HTTP with fallbacks: Delta and other mobile executors vary in which
-- request primitive exists or works for cross-domain URLs.
local function fetchOnce(url)
    local res
    -- request/http_request first: on Delta these work where game:HttpGet returns "".
    if type(request) == "function" then
        local ok, r = pcall(request, { Url = url, Method = "GET" })
        if ok then
            if type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
                return r.Body
            elseif type(r) == "string" and #r > 0 then
                return r
            end
        end
    end
    if type(game.HttpGet) == "function" then
        local ok, r = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(r) == "string" and #r > 0 then
            return r
        end
    end
    if type(game.HttpGetAsync) == "function" then
        local ok, r = pcall(function()
            return game:HttpGetAsync(url)
        end)
        if ok and type(r) == "string" and #r > 0 then
            return r
        end
    end
    if type(http_request) == "function" then
        local ok, r = pcall(http_request, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
            return r.Body
        end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok, r = pcall(syn.request, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
            return r.Body
        end
    end
    res = getGlobal("request") or getGlobal("http_request")
    if type(res) == "function" then
        local ok, r = pcall(res, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
            return r.Body
        end
    end
    return nil
end

-- No api.github.com call here: Delta mobile blocks/blackholes api.github.com, which used to
-- stall the loader before any game module fetch. Branch paths + a unique cache-buster query
-- are enough; CDN mirrors cover executors that block raw.githubusercontent.com.
local resolvedSha = nil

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
    return report(msg)
end

local slug = places[game.PlaceId] or universes[game.GameId] or "universal"

do
    local missing = {}
    local function need(ok, name)
        if not ok then
            missing[#missing + 1] = name
        end
    end
    need(type(getgenv) == "function" or type(getfenv) == "function", "getgenv/getfenv")
    need(type(loadstring) == "function" or type(load) == "function", "loadstring/load")
    need(
        type(game.HttpGet) == "function"
            or type(game.HttpGetAsync) == "function"
            or type(request) == "function"
            or type(http_request) == "function"
            or (type(syn) == "table" and type(syn.request) == "function"),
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

local env = sharedEnv()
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

-- Immutable commit pin for game modules/UI: branch paths (main) get stuck behind CDN
-- caches (raw.githubusercontent served a stale loader while ?t= was set), SHA URLs never do.
local PINNED = "ce004795a7365a48ee4395ef267ffb1e9b7abe23"

local function candidateUrls(path)
    local q = "?cb=" .. REV
    local list = {
        "https://raw.githubusercontent.com/" .. REPO .. "/" .. PINNED .. "/" .. path .. q,
        "https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. PINNED .. "/" .. path .. q,
        "https://raw.githack.com/" .. REPO .. "/" .. PINNED .. "/" .. path .. q,
        "https://cdn.statically.io/gh/" .. REPO .. "/" .. PINNED .. "/" .. path .. q,
        base .. path .. q,
        "https://cdn.jsdelivr.net/gh/" .. REPO .. "@main/" .. path .. q,
    }
    return list
end

-- Some executors only expose `load`, others only `loadstring`.
local loadChunk = (type(loadstring) == "function" and loadstring) or (type(load) == "function" and load) or nil

-- Try the compiler and return the real error text (pcall keeps the 2nd return value).
local function tryLoad(src, name)
    if type(loadChunk) ~= "function" then
        return nil, "loadstring/load unavailable"
    end
    local ok, fn, err = pcall(loadChunk, src, name)
    if ok and type(fn) == "function" then
        return fn
    end
    local firstErr = ok and err or fn
    local ok2, fn2, err2 = pcall(loadChunk, src)
    if ok2 and type(fn2) == "function" then
        return fn2
    end
    local secondErr = ok2 and err2 or fn2
    -- Some mobile executors choke on non-ASCII bytes (comment "-- WIS ?? Blade Ball").
    local clean = src:gsub("[\128-\255]", "")
    if clean ~= src then
        local ok3, fn3, err3 = pcall(loadChunk, clean, name)
        if ok3 and type(fn3) == "function" then
            return fn3
        end
        local ok4, fn4, err4 = pcall(loadChunk, clean)
        if ok4 and type(fn4) == "function" then
            return fn4
        end
        secondErr = secondErr or (ok4 and err4 or fn4)
    end
    return nil, tostring(secondErr or firstErr or err or "loadstring returned nil")
end

-- Delta's Luau compiler caps chunk-scope locals at 200; the module has 243.
-- Strip `local` from column-0 declarations so they resolve as globals in a private
-- env snapshot (no pollution of getgenv), bringing chunk registers near zero.
local function flattenTopLevelLocals(src)
    local out = {}
    local count = 0
    local text = (src:gsub("\r\n", "\n") .. "\n")
    for line in text:gmatch("([^\n]*)\n") do
        local rep = line
        if line:match("^local%s+function%s+") then
            rep = line:gsub("^local%s+", "", 1)
            count = count + 1
        elseif line:match("^local%s+[%a_]") then
            rep = line:gsub("^local%s+", "", 1)
            if rep:match("^[%a_][%w_,%s]*$") then
                rep = rep .. " = nil"
            end
            count = count + 1
        end
        out[#out + 1] = rep
    end
    return table.concat(out, "\n"), count
end

local function compileFlat(body, name)
    if type(setfenv) ~= "function" or type(getfenv) ~= "function" then
        return nil, "setfenv/getfenv unavailable"
    end
    local flat, n = flattenTopLevelLocals(body)
    if n == 0 then
        return nil, "no top-level locals found"
    end
    local fn, err = tryLoad(flat, name)
    if not fn then
        return nil, "flattened compile failed: " .. tostring(err)
    end
    local okEnv, baseEnv = pcall(getfenv)
    if not okEnv or type(baseEnv) ~= "table" then
        return nil, "getfenv returned no table"
    end
    local priv = {}
    for k, v in pairs(baseEnv) do
        priv[k] = v
    end
    setmetatable(priv, { __index = baseEnv })
    setfenv(fn, priv)
    return fn
end

local function compileCode(body, name)
    local fn, err = tryLoad(body, name)
    if fn then
        return fn
    end
    local msg = tostring(err)
    if msg:find("local registers", 1, true) or msg:find("exceeded limit", 1, true) then
        local flatFn, flatErr = compileFlat(body, name)
        if flatFn then
            return flatFn
        end
        return nil, msg .. " | flat: " .. tostring(flatErr)
    end
    return nil, msg
end

local function compile(path)
    local lastErr = "no URL candidates"
    for _, url in ipairs(candidateUrls(path)) do
        local blob = fetchOnce(url)
        if type(blob) == "string" and #blob >= HEADER and string.sub(blob, 1, 4) == MAGIC then
            local okDec, body = pcall(decrypt, blob)
            if okDec and type(body) == "string" and #body >= 64 then
                local fn, loadErr = compileCode(body, "=" .. path)
                if fn then
                    return fn
                end
                lastErr = path .. ": compile failed: " .. tostring(loadErr)
            else
                lastErr = path .. ": decrypt failed: " .. tostring(body)
            end
        else
            lastErr = path .. ": download failed (" .. url:sub(1, 60) .. ")"
        end
    end
    return nil, lastErr
end

local runOk, runErr = xpcall(function()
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
        report("UI path failed in this executor (" .. firstErr:sub(1, 160) .. "); running headless.")
        result = result2
    else
        env.BBAP_LOAD_ERR = nil
    end
    if uiErr and library == nil then
        report("UI skipped: " .. tostring(uiErr):sub(1, 160))
    end

    local handle = {
        slug = slug,
        version = type(result) == "table" and result.version or tostring(result),
        api = type(result) == "table" and result or nil,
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
end, function(e)
    return (debug and debug.traceback and debug.traceback(tostring(e), 2)) or tostring(e)
end)

if not runOk then
    return die("loader error: " .. tostring(runErr))
end
return runErr
