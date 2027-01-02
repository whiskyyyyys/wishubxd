-- WIS probe: run in Blade Ball on the device that fails. Loads the pinned loader, then reports.
local REPO = "whiskyyyyys/wishubxd"
local LOADER_SHA = "2013b9c9ed7e1451b27fa807aa05a3386e2596bb"
local lines = {}
local label
local function refresh() if label then label.Text = table.concat(lines, "\n") end end
local function add(s) lines[#lines + 1] = tostring(s); pcall(warn, "[probe] " .. tostring(s)); refresh() end

pcall(function()
    local plr = game:GetService("Players").LocalPlayer
    local pg = plr:FindFirstChildOfClass("PlayerGui") or plr:WaitForChild("PlayerGui", 10)
    local old = pg:FindFirstChild("WIS_PROBE")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "WIS_PROBE"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2147483000
    gui.Parent = pg
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -16, 0, 300)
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
        if ok and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body end
    end
    if type(game.HttpGet) == "function" then
        local ok, r = pcall(game.HttpGet, game, url)
        if ok and type(r) == "string" and #r > 0 then return r end
    end
    return nil
end

local g = nil
pcall(function() g = getgenv() end)
local execName = "?"
pcall(function() local ok, n = pcall(identifyexecutor); if ok and n then execName = tostring(n) end end)
add("=== WIS probe " .. execName .. " ===")
local touch, kb = "?", "?"
pcall(function()
    local uis = game:GetService("UserInputService")
    touch, kb = tostring(uis.TouchEnabled), tostring(uis.KeyboardEnabled)
end)
add("device touch=" .. touch .. " kb=" .. kb .. " game=" .. tostring(game.GameId) .. " place=" .. tostring(game.PlaceId))
add("caps: getupvalues=" .. type(getupvalues) .. " getupvalue=" .. type(getupvalue) .. " getgc=" .. type(getgc) .. " firesignal=" .. type(firesignal))
add("caps2: setfenv=" .. type(setfenv) .. " getfenv=" .. type(getfenv) .. " getthreadidentity=" .. type(getthreadidentity) .. " setthreadidentity=" .. type(setthreadidentity))
add("caps3: getconnections=" .. type(getconnections) .. " getsignal=" .. type(getsignal) .. " getgenv=" .. type(getgenv) .. " gethui=" .. type(gethui) .. " buffer=" .. type(buffer) .. " filtergc=" .. type(filtergc))
local vim = "nil"
pcall(function()
    local ok, svc = pcall(game.GetService, game, "VirtualInputManager")
    vim = tostring(ok and svc ~= nil)
end)
add("vim=" .. vim .. " debug.getupvalue=" .. tostring(type(debug) == "table" and type(debug.getupvalue) or "nil") .. " debug.setupvalue=" .. tostring(type(debug) == "table" and type(debug.setupvalue) or "nil"))
add("errors before: __WIS_ERR=" .. tostring(g and g.__WIS_ERR) .. " | BBAP_LOAD_ERR=" .. tostring(g and g.BBAP_LOAD_ERR))

local src = http("https://raw.githubusercontent.com/" .. REPO .. "/" .. LOADER_SHA .. "/loader.luau?t=" .. os.time())
if not src then
    src = http("https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. LOADER_SHA .. "/loader.luau?t=" .. os.time())
end
if not src then
    add("loader fetch FAIL semua host")
    return
end
add("loader fetched=" .. #src)
local compiler = type(loadstring) == "function" and loadstring or load
local fn, cerr = compiler(src, "=wis_loader")
add("loader compile=" .. tostring(fn ~= nil) .. " " .. tostring(cerr or ""))
if not fn then return end
local trace = (type(debug) == "table" and type(debug.traceback) == "function") and debug.traceback or tostring
local okRun, runErr = xpcall(fn, trace)
add("loader run ok=" .. tostring(okRun) .. (okRun and "" or (" err=" .. tostring(runErr):sub(1, 220))))
task.wait(2.5)

local h = g and g.__WIS and g.__WIS.bladeball
local api = h and h.api
if api and api.st then
    add("module=" .. tostring(api.version) .. " build=" .. tostring(api.build))
    add("cfg.parryInput=" .. tostring(api.cfg and api.cfg.parryInput) .. " cfg.pressMode=" .. tostring(api.cfg and api.cfg.pressMode))
    local okM, mode = pcall(api.st.parryInputMode)
    add("resolved mode=" .. tostring(okM and mode or ("ERR " .. tostring(mode))))
    add("state press=" .. tostring(api.st.press) .. " deflect=" .. tostring(api.st.deflect) .. " whiff=" .. tostring(api.st.whiff) .. " death=" .. tostring(api.st.death))
    if type(api.inputCaps) == "function" then
        local okC, capsText = pcall(api.inputCaps)
        add("input caps=" .. tostring(okC and capsText or capsText))
    end
    local okD, diag = pcall(function() return api.diagnostics() end)
    if okD and diag ~= nil then add("diagnostics=" .. tostring(diag):sub(1, 420)) end
else
    add("module api missing. __WIS=" .. tostring(g and g.__WIS ~= nil) .. " __WIS_ERR=" .. tostring(g and g.__WIS_ERR) .. " BBAP_LOAD_ERR=" .. tostring(g and g.BBAP_LOAD_ERR))
end
add("=== selesai, tap Copy log ===")
