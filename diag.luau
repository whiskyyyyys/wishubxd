-- WIS diag: paste-run whole file in Delta. No external loader needed to start.
-- Keeps a draggable panel with every stage + a Copy button so nothing gets lost.
local REPO = "whiskyyyyys/wishubxd"
local LOADER_SHA = "d6b7855d222e71b3d1afacc8d6127a2eb3de34ef"
local MODULE_SHA = "153a63fa26b0b4104f311df439335e1f6f6e068b"
local REV = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))

local lines = {}
local label
local function refresh()
    if label then
        label.Text = table.concat(lines, "\n")
    end
end
local function add(s)
    lines[#lines + 1] = tostring(s)
    pcall(warn, "[WIS diag] " .. tostring(s))
    refresh()
end

local okGui, guiErr = pcall(function()
    local plr = game:GetService("Players").LocalPlayer
    local pg = plr:FindFirstChildOfClass("PlayerGui") or plr:WaitForChild("PlayerGui", 10)
    local old = pg:FindFirstChild("WIS_DIAG")
    if old then
        old:Destroy()
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "WIS_DIAG"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2147483000
    gui.Parent = pg

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -16, 0, 320)
    frame.Position = UDim2.new(0, 8, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    frame.BackgroundTransparency = 0.04
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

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
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -130, 0, 6)
    close.Text = "X"
    close.Font = Enum.Font.SourceSansBold
    close.TextSize = 15
    close.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    close.TextColor3 = Color3.new(1, 1, 1)
    close.BorderSizePixel = 0
    close.Parent = frame
    close.Activated:Connect(function()
        gui:Destroy()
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

    copy.Activated:Connect(function()
        if type(setclipboard) == "function" then
            pcall(setclipboard, table.concat(lines, "\n"))
            copy.Text = "Copied"
        else
            copy.Text = "no clip"
        end
    end)
end)
if not okGui then
    pcall(warn, "[WIS diag] gui failed: " .. tostring(guiErr))
end

local function http(url)
    local errs = {}
    local req = nil
    pcall(function()
        req = rawget(getfenv(), "request")
    end)
    if type(req) ~= "function" and type(request) == "function" then
        req = request
    end
    if type(req) == "function" then
        local ok, r = pcall(req, { Url = url, Method = "GET" })
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
            return r.Body, "request"
        end
        if ok and type(r) == "string" and #r > 0 then
            return r, "request(str)"
        end
        errs[#errs + 1] = "request=" .. tostring(ok and "empty" or tostring(r):sub(1, 60))
    else
        errs[#errs + 1] = "request=nil"
    end
    if type(game.HttpGet) == "function" then
        local ok, r = pcall(game.HttpGet, game, url)
        if ok and type(r) == "string" and #r > 0 then
            return r, "HttpGet"
        end
        errs[#errs + 1] = "HttpGet=" .. tostring(ok and "empty" or tostring(r):sub(1, 60))
    else
        errs[#errs + 1] = "HttpGet=nil"
    end
    if type(game.HttpGetAsync) == "function" then
        local ok, r = pcall(game.HttpGetAsync, game, url)
        if ok and type(r) == "string" and #r > 0 then
            return r, "HttpGetAsync"
        end
        errs[#errs + 1] = "HttpGetAsync=" .. tostring(ok and "empty" or tostring(r):sub(1, 60))
    end
    return nil, table.concat(errs, " ; ")
end

local function safe(name, fn)
    local ok, res = pcall(fn)
    if ok then
        add(name .. "=" .. tostring(res))
    else
        add(name .. " ERR: " .. tostring(res):sub(1, 140))
    end
    return res
end

add("=== WIS diag " .. REV .. " ===")
local execName = "?"
pcall(function()
    local ok, n = pcall(identifyexecutor)
    if ok and n then
        execName = tostring(n)
    end
end)
add("executor=" .. execName)
local g = nil
pcall(function()
    g = getgenv()
end)
add("getgenv=" .. type(g) .. " loadstring=" .. type(loadstring) .. " request=" .. type(request) .. " HttpGet=" .. type(game.HttpGet) .. " setclipboard=" .. type(setclipboard))
add("game=" .. tostring(game.PlaceId) .. " universe=" .. tostring(game.GameId))
if game.GameId ~= 4777817887 then
    add("NOTE: ini BUKAN Blade Ball (universe harus 4777817887)")
end
safe("buffer lib", function()
    return tostring(type(buffer))
end)

add("--- HTTP test ---")
local modUrl = "https://raw.githubusercontent.com/" .. REPO .. "/" .. MODULE_SHA .. "/games/bladeball.enc?cb=" .. REV
local okMod, modBody, modVia = pcall(http, modUrl)
if okMod and modBody then
    add("module raw ok: " .. #modBody .. " bytes via " .. tostring(modVia) .. " magic=" .. string.sub(modBody, 1, 4))
else
    add("module raw FAIL: " .. tostring(modVia or modBody))
end

add("--- loader ---")
local loaderUrls = {
    "https://raw.githubusercontent.com/" .. REPO .. "/" .. LOADER_SHA .. "/loader.luau?cb=" .. REV,
    "https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. LOADER_SHA .. "/loader.luau?cb=" .. REV,
    "https://raw.githack.com/" .. REPO .. "/" .. LOADER_SHA .. "/loader.luau?cb=" .. REV,
    "https://raw.githubusercontent.com/" .. REPO .. "/main/loader.luau?cb=" .. REV,
}
local src, srcVia
for i, u in ipairs(loaderUrls) do
    local okL, body, via = pcall(http, u)
    if okL and type(body) == "string" and #body > 500 then
        src, srcVia = body, tostring(via) .. " " .. u:sub(1, 60)
        add("loader URL " .. i .. " ok: " .. #body .. " bytes via " .. tostring(via) .. " hasPin=" .. tostring(body:find("PINNED", 1, true) ~= nil))
        break
    else
        add("loader URL " .. i .. " FAIL: " .. tostring(via or body):sub(1, 100))
    end
end
if not src then
    add("STOP: loader download gagal semua host")
    return
end
local chunk, cerr = loadstring(src, "=wis_loader")
add("loader compile=" .. tostring(chunk ~= nil) .. " " .. tostring(cerr or ""))
if not chunk then
    return
end
local trace = (type(debug) == "table" and type(debug.traceback) == "function") and debug.traceback or tostring
local okRun, runErr = xpcall(chunk, trace)
add("loader run ok=" .. tostring(okRun))
if not okRun then
    add("loader error: " .. tostring(runErr):sub(1, 300))
end
if g then
    add("after: __WIS=" .. type(g.__WIS) .. " __WIS_ERR=" .. tostring(g.__WIS_ERR):sub(1, 120) .. " BBAP_LOAD_ERR=" .. tostring(g.BBAP_LOAD_ERR):sub(1, 160) .. " BBAP=" .. tostring(g.BBAP ~= nil))
end
add("=== selesai, tap Copy log ===")
