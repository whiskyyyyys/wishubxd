-- WIS diag2: loadstring/compile probe on the real module plaintext.
local REPO = "whiskyyyyys/wishubxd"
local MODULE_SHA = "153a63fa26b0b4104f311df439335e1f6f6e068b"
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
local lines = {}
local label
local function refresh() if label then label.Text = table.concat(lines, "\n") end end
local function add(s) lines[#lines + 1] = tostring(s); pcall(warn, "[diag2] " .. tostring(s)); refresh() end

pcall(function()
    local plr = game:GetService("Players").LocalPlayer
    local pg = plr:FindFirstChildOfClass("PlayerGui") or plr:WaitForChild("PlayerGui", 10)
    local old = pg:FindFirstChild("WIS_DIAG2")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "WIS_DIAG2"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2147483000
    gui.Parent = pg
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -16, 0, 330)
    frame.Position = UDim2.new(0, 8, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    frame.BackgroundTransparency = 0.04
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    local copy = Instance.new("TextButton")
    copy.Size = UDim2.new(0, 88, 0, 30)
    copy.Position = UDim2.new(1, -94, 0, 6)
    copy.Text = "Copy log"
    copy.Font = Enum.Font.SourceSansBold
    copy.TextSize = 14
    copy.BackgroundColor3 = Color3.fromRGB(40, 90, 160)
    copy.TextColor3 = Color3.new(1, 1, 1)
    copy.BorderSizePixel = 0
    copy.Parent = frame
    copy.Activated:Connect(function()
        if type(setclipboard) == "function" then
            pcall(setclipboard, table.concat(lines, "\n"))
            copy.Text = "Copied"
        end
    end)
    local box = Instance.new("ScrollingFrame")
    box.Size = UDim2.new(1, -12, 1, -44)
    box.Position = UDim2.new(0, 6, 0, 40)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ScrollBarThickness = 4
    box.AutomaticCanvasSize = Enum.AutomaticSize.Y
    box.CanvasSize = UDim2.new(0, 0, 0, 0)
    box.Parent = frame
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -8, 0, 0)
    label.AutomaticSize = Enum.AutomaticSize.Y
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Code
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(225, 225, 230)
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Text = ""
    label.Parent = box
end)

local function http(url)
    local req = nil
    pcall(function() req = rawget(getfenv(), "request") end)
    if type(req) ~= "function" and type(request) == "function" then req = request end
    if type(req) == "function" then
        local ok, r = pcall(req, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body, "request" end
    end
    if type(game.HttpGet) == "function" then
        local ok, r = pcall(game.HttpGet, game, url)
        if ok and type(r) == "string" and #r > 0 then return r, "HttpGet" end
    end
    return nil
end

add("=== WIS diag2 " .. REV .. " ===")
add("loadstring=" .. type(loadstring) .. " load=" .. type(load) .. " getfenv=" .. type(getfenv) .. " bit32=" .. type(bit32) .. " (g)loadstring=" .. type(getgenv and getgenv().loadstring))

local function try(name, fn)
    local ok, a, b = pcall(fn)
    if ok then
        add(name .. ": ok a=" .. type(a) .. " b=" .. tostring(b):sub(1, 120))
    else
        add(name .. ": ERR " .. tostring(a):sub(1, 140))
    end
end

try("tiny compile only", function() return loadstring("return 1") end)
try("tiny run", function() local f = loadstring("return 1"); return f and f() or "fn=nil" end)
try("pad 260k", function() return loadstring("return 1" .. string.rep(" ", 260000)) end)
try("utf8 comment", function() return loadstring("-- WIS \195\183 x\nreturn 1") end)
try("syntax err", function() return loadstring("return (") end)
try("load tiny", function() return load("return 1", "=t") end)

add("--- fetch module ---")
local urls = {
    "https://raw.githubusercontent.com/" .. REPO .. "/" .. MODULE_SHA .. "/games/bladeball.enc?cb=" .. REV,
    "https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. MODULE_SHA .. "/games/bladeball.enc?cb=" .. REV,
    "https://raw.githack.com/" .. REPO .. "/" .. MODULE_SHA .. "/games/bladeball.enc?cb=" .. REV,
}
local blob, via
for i, u in ipairs(urls) do
    local b, v = http(u)
    if type(b) == "string" and #b > 1000 then blob, via = b, v .. "#" .. i; break end
    add("url " .. i .. " fail")
end
if not blob then add("STOP no blob"); return end
add("blob=" .. #blob .. " via " .. tostring(via) .. " magic=" .. blob:sub(1, 4))

local KEY_HEX = "358ef96b4da3e5c06f1fcdb5c725876e7df986f4659f36598f70ee14caa2f0e1"
local MASK = 0xFFFFFFFF
local bxor, band, rotl, extract = bit32.bxor, bit32.band, bit32.lrotate, bit32.extract
local function u32(s, p) local a, b, c, d = string.byte(s, p, p + 3); return a + b * 256 + c * 65536 + d * 16777216 end
local function qr(w, a, b, c, d)
    local wa, wb, wc, wd = w[a], w[b], w[c], w[d]
    wa = band(wa + wb, MASK); wd = rotl(bxor(wd, wa), 16)
    wc = band(wc + wd, MASK); wb = rotl(bxor(wb, wc), 12)
    wa = band(wa + wb, MASK); wd = rotl(bxor(wd, wa), 8)
    wc = band(wc + wd, MASK); wb = rotl(bxor(wb, wc), 7)
    w[a], w[b], w[c], w[d] = wa, wb, wc, wd
end
local function blk(k, n0, n1, n2, ctr)
    local w = { 0x61707865, 0x3320646E, 0x79622D32, 0x6B206574, k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8], ctr, n0, n1, n2 }
    local s = { table.unpack(w) }
    for _ = 1, 10 do
        qr(w, 1, 5, 9, 13); qr(w, 2, 6, 10, 14); qr(w, 3, 7, 11, 15); qr(w, 4, 8, 12, 16)
        qr(w, 1, 6, 11, 16); qr(w, 2, 7, 12, 13); qr(w, 3, 8, 9, 14); qr(w, 4, 5, 10, 15)
    end
    local by = {}
    for i = 1, 16 do
        local v = band(w[i] + s[i], MASK)
        local o = (i - 1) * 4
        by[o + 1] = extract(v, 0, 8); by[o + 2] = extract(v, 8, 8); by[o + 3] = extract(v, 16, 8); by[o + 4] = extract(v, 24, 8)
    end
    return string.char(table.unpack(by))
end
local rk = KEY_HEX:gsub("..", function(h) return string.char(tonumber(h, 16)) end)
local kw = {}
for i = 1, 8 do kw[i] = u32(rk, (i - 1) * 4 + 1) end
local n0, n1, n2 = u32(blob, 5), u32(blob, 9), u32(blob, 13)
local bodyLen = #blob - 16
local out = {}
local ctr, pos = 1, 0
while pos < bodyLen do
    local ks = blk(kw, n0, n1, n2, ctr)
    local take = math.min(64, bodyLen - pos)
    local ch = {}
    local ib = 17 + pos
    for j = 1, take do ch[j] = string.char(bxor(string.byte(blob, ib + j - 1), string.byte(ks, j))) end
    out[#out + 1] = table.concat(ch)
    pos = pos + take
    ctr = ctr + 1
end
local plain = table.concat(out)
add("plain=" .. #plain .. " expect=259308 head=" .. plain:sub(1, 24):gsub("\n", "\\n"))
add("tail=[" .. plain:sub(-24):gsub("\n", "\\n") .. "] fab=" .. tostring(plain:find("set_floating_button(true)", 1, true) ~= nil))

local ok1, f1, e1 = pcall(loadstring, plain, "=bb")
add("loadstring(plain,name): ok=" .. tostring(ok1) .. " fn=" .. type(f1) .. " err=" .. tostring(e1):sub(1, 160))
if type(f1) ~= "function" then
    local ok2, f2, e2 = pcall(loadstring, plain)
    add("loadstring(plain): ok=" .. tostring(ok2) .. " fn=" .. type(f2) .. " err=" .. tostring(e2):sub(1, 160))
end
local ascii = plain:gsub("[\128-\255]", "")
if #ascii ~= #plain then
    add("non-ascii bytes=" .. (#plain - #ascii))
    local okA, fA, eA = pcall(loadstring, ascii, "=bb")
    add("loadstring(ascii): ok=" .. tostring(okA) .. " fn=" .. type(fA) .. " err=" .. tostring(eA):sub(1, 160))
end
if type(load) == "function" then
    local ok3, f3, e3 = pcall(load, plain, "=bb")
    add("load(plain): ok=" .. tostring(ok3) .. " fn=" .. type(f3) .. " err=" .. tostring(e3):sub(1, 160))
end
add("=== selesai, tap Copy log ===")
