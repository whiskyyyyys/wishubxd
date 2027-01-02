-- WIS boot: self-diagnosing outer loader for Delta mobile/PC.
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
local function show(msg, col)
    pcall(warn, msg)
    pcall(function()
        local g = getgenv()
        if type(g) == "table" then
            g.__WIS_BOOT = msg
        end
        local plr = game:GetService("Players").LocalPlayer
        local pg = plr:FindFirstChildOfClass("PlayerGui")
        if not pg then
            return
        end
        local old = pg:FindFirstChild("WIS_BOOT_UI")
        if old then
            old:Destroy()
        end
        local gui = Instance.new("ScreenGui")
        gui.Name = "WIS_BOOT_UI"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 2147483000
        gui.Parent = pg
        local btn = Instance.new("TextButton")
        btn.AnchorPoint = Vector2.new(0, 1)
        btn.Position = UDim2.new(0, 10, 1, -20)
        btn.Size = UDim2.new(1, -20, 0, 0)
        btn.AutomaticSize = Enum.AutomaticSize.Y
        btn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        btn.BackgroundTransparency = 0.05
        btn.BorderSizePixel = 0
        btn.TextWrapped = true
        btn.Font = Enum.Font.Code
        btn.TextSize = 14
        btn.TextColor3 = col or Color3.fromRGB(255, 110, 110)
        btn.Text = msg
        btn.Parent = gui
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.PaddingTop = UDim.new(0, 8)
        pad.PaddingBottom = UDim.new(0, 8)
        pad.Parent = btn
        btn.Activated:Connect(function()
            if type(setclipboard) == "function" then
                pcall(setclipboard, msg)
                btn.Text = "COPIED: " .. msg
            end
        end)
    end)
end

local function get(url)
    if type(game.HttpGet) == "function" then
        local ok, r = pcall(game.HttpGet, game, url)
        if ok and type(r) == "string" and #r > 200 then
            return r
        end
    end
    if type(game.HttpGetAsync) == "function" then
        local ok, r = pcall(game.HttpGetAsync, game, url)
        if ok and type(r) == "string" and #r > 200 then
            return r
        end
    end
    local names = { "request", "http_request" }
    for _, name in ipairs(names) do
        local fn = rawget(getfenv(), name)
        if type(fn) ~= "function" then
            fn = _G[name]
        end
        if type(fn) == "function" then
            local ok, r = pcall(fn, { Url = url, Method = "GET" })
            if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 200 then
                return r.Body
            end
            if ok and type(r) == "string" and #r > 200 then
                return r
            end
        end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok, r = pcall(syn.request, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 200 then
            return r.Body
        end
    end
    return nil
end

local PIN = "579ba05c122a63dd4d8cc65a508c499042a1700f"
local urls = {
    "https://raw.githubusercontent.com/whiskyyyyys/wishubxd/" .. PIN .. "/loader.luau?t=" .. REV,
    "https://cdn.jsdelivr.net/gh/whiskyyyyys/wishubxd@" .. PIN .. "/loader.luau?t=" .. REV,
    "https://raw.githack.com/whiskyyyyys/wishubxd/" .. PIN .. "/loader.luau?t=" .. REV,
    "https://cdn.statically.io/gh/whiskyyyyys/wishubxd/" .. PIN .. "/loader.luau?t=" .. REV,
    "https://raw.githubusercontent.com/whiskyyyyys/wishubxd/main/loader.luau?t=" .. REV,
}

show("WIS boot: mulai, coba download loader...", Color3.fromRGB(140, 200, 255))
local src, used
for _, u in ipairs(urls) do
    src = get(u)
    if src then
        used = u
        break
    end
end
if not src then
    show("WIS: download loader GAGAL di semua host. HttpGet=" .. tostring(type(game.HttpGet)) .. " request=" .. tostring(type(request)))
    return
end
show("WIS boot: dapat " .. #src .. " byte dari " .. used:sub(1, 48), Color3.fromRGB(140, 200, 255))
local fn, err = loadstring(src, "=wis_loader")
if not fn then
    show("WIS: compile loader GAGAL: " .. tostring(err))
    return
end
local ok, err2 = pcall(fn)
if not ok then
    show("WIS: runtime loader GAGAL: " .. tostring(err2))
    return
end
local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
local b = pg and pg:FindFirstChild("WIS_BOOT_UI")
if b then
    b:Destroy()
end
