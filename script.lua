--[[ ============================================================
     VAIPERX  |  [WILD WEST] Arena Revolver
     Aimbot (camera-safe @ prio 210) + ESP  |  Pixel Black/Red UI
     v2.1  -  fix minimize bug + pixel logo
     ============================================================ ]]
if getgenv().VAIPERX then pcall(getgenv().VAIPERX.Stop) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local LP         = Players.LocalPlayer

local Hub = { Running = true, Flags = {}, Conns = {}, ESP = {} }
getgenv().VAIPERX = Hub
local F = Hub.Flags

F.Enabled    = false
F.FOV        = 180
F.Smooth     = 0.55
F.Part       = "Head"
F.Visible    = true
F.TeamCheck  = true
F.MaxDist    = 700
F.Trigger    = "On Fire"
F.AutoShoot  = false
F.ShootDelay = 0.12
F.ShowFOV    = true
F.ESP        = false
F.ESPColor   = Color3.fromRGB(255, 30, 60)
F.ESPBox     = true
F.ESPTracer  = true
F.ESPName    = true
F.ESPHealth  = true
F.ESPDist    = true
F.ESPChams   = true
F.ESPMaxDist = 900
F.IgnoreBots = false
F.MouseDown  = false
F.Toggled    = false

local C = {
    bg     = Color3.fromRGB(8, 8, 10),
    panel  = Color3.fromRGB(15, 15, 19),
    panel2 = Color3.fromRGB(21, 21, 27),
    line   = Color3.fromRGB(52, 14, 20),
    red    = Color3.fromRGB(255, 30, 60),
    redDim = Color3.fromRGB(140, 14, 32),
    redHot = Color3.fromRGB(255, 120, 140),
    text   = Color3.fromRGB(230, 230, 238),
    dim    = Color3.fromRGB(120, 120, 136),
    black  = Color3.fromRGB(0, 0, 0),
}
local FP = Enum.Font.Arcade
local FM = Enum.Font.Code

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    if parent then o.Parent = parent end
    return o
end

-- ================= UI =================
local gui = mk("ScreenGui", {
    Name = "VAIPERX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 99999,
}, (gethui and gethui()) or game:GetService("CoreGui"))
Hub.Gui = gui

local W, H = 580, 420
local glow = mk("Frame", {
    Size = UDim2.fromOffset(W + 10, H + 10), Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 1,
}, gui)
local glowStroke = mk("UIStroke", { Thickness = 3, Color = C.red, Transparency = 0.6,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, glow)

local main = mk("Frame", {
    Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.bg,
    BorderSizePixel = 0, ZIndex = 2, ClipsDescendants = true,
}, gui)
Hub.Main = main

local mainStroke = mk("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1),
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, main)
local grad = mk("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, C.redDim),
        ColorSequenceKeypoint.new(0.30, C.red),
        ColorSequenceKeypoint.new(0.45, C.redHot),
        ColorSequenceKeypoint.new(0.60, C.red),
        ColorSequenceKeypoint.new(1.00, C.redDim),
    }),
}, mainStroke)

-- ===== PIXEL LOGO BUILDER =====
local function pixelArt(parent, map, palette, cell, pos)
    local rows = #map
    local cols = #map[1]
    local box = mk("Frame", {
        Size = UDim2.fromOffset(cols * cell, rows * cell),
        Position = pos or UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1, ZIndex = 6,
    }, parent)
    for y = 1, rows do
        local row = map[y]
        for x = 1, #row do
            local ch = row:sub(x, x)
            local col = palette[ch]
            if col then
                mk("Frame", {
                    Size = UDim2.fromOffset(cell, cell),
                    Position = UDim2.fromOffset((x - 1) * cell, (y - 1) * cell),
                    BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 6,
                }, box)
            end
        end
    end
    return box
end

-- title bar
local titleBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, ZIndex = 3 }, main)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 4 }, titleBar)

-- logo emblem (pixel "V" fang)
local V_MAP = {
    "X.....X",
    "X.....X",
    "XX...XX",
    ".X...X.",
    ".XX.XX.",
    "..X.X..",
    "...X...",
}
local V_PAL = {
    X = C.red,
}
local logoHolder = mk("Frame", {
    Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(12, 4),
    BackgroundColor3 = C.black, BorderSizePixel = 0, ZIndex = 5,
}, titleBar)
mk("UIStroke", { Thickness = 1, Color = C.redDim, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, logoHolder)
local logoGlow = mk("UIStroke", { Thickness = 2, Color = C.red, Transparency = 0.5,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, logoHolder)
local logoBox = pixelArt(logoHolder, V_MAP, V_PAL, 4, UDim2.fromOffset(3, 3))

-- wordmark
local wordGlow = mk("TextLabel", { Size = UDim2.new(0, 200, 0, 26), Position = UDim2.fromOffset(56, 3),
    BackgroundTransparency = 1, Font = FP, Text = "VAIPERX", TextSize = 22,
    TextColor3 = C.red, TextTransparency = 0.55, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, titleBar)
local word = mk("TextLabel", { Size = UDim2.new(0, 200, 0, 26), Position = UDim2.fromOffset(56, 3),
    BackgroundTransparency = 1, Font = FP, Text = "VAIPERX", TextSize = 22,
    TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 }, titleBar)
mk("TextLabel", { Size = UDim2.new(0, 240, 0, 14), Position = UDim2.fromOffset(57, 26),
    BackgroundTransparency = 1, Font = FM, Text = "// ARENA REVOLVER", TextSize = 11,
    TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 }, titleBar)

local function topBtn(txt, xoff, col, cb)
    local b = mk("TextButton", { Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, xoff, 0, 10),
        BackgroundColor3 = C.panel2, BorderSizePixel = 0, Font = FM, Text = txt, TextSize = 14,
        TextColor3 = col, AutoButtonColor = false, ZIndex = 7 }, titleBar)
    mk("UIStroke", { Thickness = 1, Color = C.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
    b.MouseButton1Click:Connect(cb)
    return b
end

local minimized = false
local minBtn
local function setMinimized(v)
    minimized = v
    main.Size = v and UDim2.fromOffset(W, 42) or UDim2.fromOffset(W, H)
    glow.Size = v and UDim2.fromOffset(W + 10, 52) or UDim2.fromOffset(W + 10, H + 10)
    if minBtn then minBtn.Text = v and "+" or "-" end
end

topBtn("X", -34, C.red, function() Hub.Stop() end)
minBtn = topBtn("-", -64, C.dim, function() setMinimized(not minimized) end)

-- drag
do
    local dragging, startPos, startIn
    titleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; startPos = main.Position; startIn = i.Position
        end
    end)
    table.insert(Hub.Conns, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startIn
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    table.insert(Hub.Conns, UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
end

-- tabs
local tabBar = mk("Frame", { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 48),
    BackgroundTransparency = 1, ZIndex = 3 }, main)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)

local contentHolder = mk("Frame", { Size = UDim2.new(1, -20, 1, -102), Position = UDim2.fromOffset(10, 78),
    BackgroundTransparency = 1, ZIndex = 3 }, main)

local pages, tabBtns = {}, {}
local function makeTab(name, order)
    local btn = mk("TextButton", { Size = UDim2.new(1 / 3, -3, 1, 0), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, Font = FP, Text = name, TextSize = 14, TextColor3 = C.dim,
        AutoButtonColor = false, LayoutOrder = order, ZIndex = 4 }, tabBar)
    local st = mk("UIStroke", { Thickness = 1, Color = C.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
    local page = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.redDim,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false, ZIndex = 3 }, contentHolder)
    mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 10) }, page)
    pages[name] = page
    tabBtns[name] = { btn = btn, st = st }
    btn.MouseButton1Click:Connect(function()
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, t in pairs(tabBtns) do
            t.btn.TextColor3 = (n == name) and C.red or C.dim
            t.btn.BackgroundColor3 = (n == name) and C.panel2 or C.panel
            t.st.Color = (n == name) and C.red or C.line
        end
    end)
    return page
end

-- widgets
local function row(parent, h)
    local r = mk("Frame", { Size = UDim2.new(1, -6, 0, h), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, ZIndex = 4 }, parent)
    mk("UIStroke", { Thickness = 1, Color = C.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r)
    return r
end

local function addSection(parent, title)
    local f = mk("Frame", { Size = UDim2.new(1, -6, 0, 24), BackgroundColor3 = C.panel2,
        BorderSizePixel = 0, ZIndex = 4 }, parent)
    mk("UIStroke", { Thickness = 1, Color = C.redDim, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
    mk("Frame", { Size = UDim2.fromOffset(3, 24), BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 5 }, f)
    mk("TextLabel", { Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1, Font = FP, Text = title, TextSize = 15, TextColor3 = C.red,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, f)
    return f
end

local function addLabel(parent, text)
    return mk("TextLabel", { Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1, Font = FM,
        Text = text, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5 }, parent)
end

local function addToggle(parent, name, default, cb)
    local r = row(parent, 30)
    mk("TextLabel", { Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = FM, Text = name, TextSize = 13, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, r)
    local box = mk("Frame", { Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -44, 0.5, -8),
        BackgroundColor3 = C.black, BorderSizePixel = 0, ZIndex = 5 }, r)
    mk("UIStroke", { Thickness = 1, Color = C.redDim, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, box)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.redDim,
        BorderSizePixel = 0, ZIndex = 6 }, box)
    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", ZIndex = 7 }, r)
    local state = default and true or false
    local function render()
        fill.Size = UDim2.new(state and 1 or 0, 0, 1, 0)
        fill.BackgroundColor3 = state and C.red or C.redDim
    end
    render()
    btn.MouseButton1Click:Connect(function()
        state = not state; render()
        if cb then pcall(cb, state) end
    end)
    return r
end

local function addSlider(parent, name, min, max, default, cb, suffix)
    local r = row(parent, 40)
    mk("TextLabel", { Size = UDim2.new(1, -100, 0, 18), Position = UDim2.fromOffset(10, 3),
        BackgroundTransparency = 1, Font = FM, Text = name, TextSize = 13, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, r)
    local val = mk("TextLabel", { Size = UDim2.fromOffset(90, 18), Position = UDim2.new(1, -100, 0, 3),
        BackgroundTransparency = 1, Font = FM, Text = "", TextSize = 13, TextColor3 = C.red,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5 }, r)
    local track = mk("Frame", { Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 28),
        BackgroundColor3 = C.black, BorderSizePixel = 0, ZIndex = 5 }, r)
    mk("UIStroke", { Thickness = 1, Color = C.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.red,
        BorderSizePixel = 0, ZIndex = 6 }, track)
    local knob = mk("Frame", { Size = UDim2.fromOffset(6, 12), Position = UDim2.new(0, -3, 0.5, -6),
        BackgroundColor3 = C.redHot, BorderSizePixel = 0, ZIndex = 7 }, track)
    local hit = mk("TextButton", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, 18),
        BackgroundTransparency = 1, Text = "", ZIndex = 8 }, r)
    local value = default
    local function set(v, fire)
        value = math.clamp(v, min, max)
        local a = (value - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, -3, 0.5, -6)
        val.Text = tostring(math.floor(value * 100 + 0.5) / 100) .. (suffix or "")
        if fire and cb then pcall(cb, value) end
    end
    set(default, false)
    local dragging = false
    local function upd(i)
        local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        set(min + (max - min) * rel, true)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; upd(i)
        end
    end)
    table.insert(Hub.Conns, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i) end
    end))
    table.insert(Hub.Conns, UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    return r
end

local function addDropdown(parent, name, options, default, cb)
    local r = row(parent, 30)
    mk("TextLabel", { Size = UDim2.new(1, -160, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = FM, Text = name, TextSize = 13, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, r)
    local btn = mk("TextButton", { Size = UDim2.fromOffset(140, 20), Position = UDim2.new(1, -150, 0.5, -10),
        BackgroundColor3 = C.black, BorderSizePixel = 0, Font = FM, Text = default, TextSize = 12,
        TextColor3 = C.red, AutoButtonColor = false, ZIndex = 6 }, r)
    mk("UIStroke", { Thickness = 1, Color = C.redDim, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
    local idx = 1
    for i, o in ipairs(options) do if o == default then idx = i end end
    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        if cb then pcall(cb, options[idx]) end
    end)
    return r
end

local function addButton(parent, name, cb)
    local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 28), BackgroundColor3 = C.panel2,
        BorderSizePixel = 0, Font = FM, Text = name, TextSize = 13, TextColor3 = C.red,
        AutoButtonColor = false, ZIndex = 5 }, parent)
    mk("UIStroke", { Thickness = 1, Color = C.redDim, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = C.redDim; b.TextColor3 = Color3.new(1, 1, 1) end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = C.panel2; b.TextColor3 = C.red end)
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return b
end

-- status bar
local statusBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -22),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, ZIndex = 3 }, main)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.line, BorderSizePixel = 0, ZIndex = 4 }, statusBar)
local statusLbl = mk("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
    BackgroundTransparency = 1, Font = FM, Text = "VAIPERX // READY", TextSize = 11,
    TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, statusBar)

-- ================= GAME LOGIC =================
local Cam = workspace.CurrentCamera
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
rp.RespectCanCollide = false

local function myTeam()
    local c = LP.Character
    return c and c:GetAttribute("Team") or nil
end

local function isAlly(m)
    if not F.TeamCheck then return false end
    local t = m:GetAttribute("Team")
    local mt = myTeam()
    return (t ~= nil and mt ~= nil and t == mt)
end

local function getEnemies()
    local list = {}
    local folder = workspace:FindFirstChild("Combatants")
    if not folder then return list end
    local myChar = LP.Character
    for _, m in ipairs(folder:GetChildren()) do
        if m:IsA("Model") and m ~= myChar and m.Name ~= LP.Name then
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and m:GetAttribute("Protected") ~= true then
                if not isAlly(m) then
                    if not (F.IgnoreBots and m:GetAttribute("IsBot") == true) then
                        table.insert(list, m)
                    end
                end
            end
        end
    end
    return list
end

local function partsOf(m)
    local list = {}
    if F.Part == "Head" then
        local h = m:FindFirstChild("Head")
        if h and h:IsA("BasePart") then table.insert(list, h) end
    elseif F.Part == "Torso" then
        for _, n in ipairs({ "UpperTorso", "Torso", "Head" }) do
            local p = m:FindFirstChild(n)
            if p and p:IsA("BasePart") then table.insert(list, p); break end
        end
    else
        for _, n in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
            local p = m:FindFirstChild(n)
            if p and p:IsA("BasePart") then table.insert(list, p) end
        end
    end
    return list
end

local function isVisible(part, m)
    local origin = Cam.CFrame.Position
    rp.FilterDescendantsInstances = { LP.Character, m }
    local res = workspace:Raycast(origin, part.Position - origin, rp)
    return res == nil
end

local function mouseHeld()
    local ok, v = pcall(function() return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end)
    if ok then return v end
    return F.MouseDown
end

local function isActive()
    if not F.Enabled then return false end
    if F.Trigger == "Always" then return true end
    if F.Trigger == "Toggle" then return F.Toggled end
    return mouseHeld()
end

local lastShot = 0
local function aimStep()
    if Cam ~= workspace.CurrentCamera then Cam = workspace.CurrentCamera end
    if not isActive() then return end

    local vp = Cam.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local camPos = Cam.CFrame.Position
    local cands = {}

    for _, m in ipairs(getEnemies()) do
        for _, part in ipairs(partsOf(m)) do
            local dist = (part.Position - camPos).Magnitude
            if dist <= F.MaxDist then
                local sp, on = Cam:WorldToViewportPoint(part.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d <= F.FOV then
                        table.insert(cands, { part = part, model = m, d = d, dist = dist })
                    end
                end
            end
        end
    end
    if #cands == 0 then return end
    table.sort(cands, function(a, b) return a.d < b.d end)

    local best
    for i = 1, math.min(#cands, 6) do
        if not F.Visible or isVisible(cands[i].part, cands[i].model) then best = cands[i]; break end
    end
    if not best then return end

    local cur = Cam.CFrame
    local delta = best.part.Position - cur.Position
    if delta.Magnitude < 0.2 then return end
    local goal = CFrame.lookAt(cur.Position, best.part.Position)
    Cam.CFrame = cur:Lerp(goal, math.clamp(F.Smooth, 0.02, 1))

    if F.AutoShoot and best.d <= 20 and os.clock() - lastShot >= F.ShootDelay then
        lastShot = os.clock()
        pcall(mouse1click)
    end
end

RunService:BindToRenderStep("VAIPERX_AIM", 210, aimStep)
Hub.AimBound = true

-- ================= ESP =================
local function mkDraw(cls, props)
    local ok, d = pcall(Drawing.new, cls)
    if not ok or not d then return nil end
    for k, v in pairs(props) do pcall(function() d[k] = v end) end
    return d
end

local function espFor(m)
    local e = Hub.ESP[m]
    if e then return e end
    e = {}
    e.box    = mkDraw("Square", { Thickness = 1, Filled = false, Color = F.ESPColor, Visible = false })
    e.hpBg   = mkDraw("Square", { Thickness = 1, Filled = true, Color = Color3.new(0, 0, 0), Visible = false })
    e.hpFg   = mkDraw("Square", { Thickness = 1, Filled = true, Color = Color3.fromRGB(0, 255, 120), Visible = false })
    e.name   = mkDraw("Text", { Size = 13, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Color3.new(1, 1, 1), Font = 3, Visible = false })
    e.dist   = mkDraw("Text", { Size = 12, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = F.ESPColor, Font = 3, Visible = false })
    e.tracer = mkDraw("Line", { Thickness = 1, Color = F.ESPColor, Transparency = 0.35, Visible = false })
    e.hl = Instance.new("Highlight")
    e.hl.Name = "VAIPERX_HL"
    e.hl.FillColor = F.ESPColor
    e.hl.FillTransparency = 0.6
    e.hl.OutlineColor = F.ESPColor
    e.hl.OutlineTransparency = 0
    e.hl.DepthMode = Enum.HighlightDepthMode.Occluded
    e.hl.Adornee = m
    e.hl.Parent = m
    Hub.ESP[m] = e
    return e
end

local function espHide(e)
    for _, k in ipairs({ "box", "hpBg", "hpFg", "name", "dist", "tracer" }) do
        if e[k] then pcall(function() e[k].Visible = false end) end
    end
end

local function espClear(e)
    for _, k in ipairs({ "box", "hpBg", "hpFg", "name", "dist", "tracer" }) do
        if e[k] then pcall(function() e[k]:Remove() end) end
    end
    if e.hl then pcall(function() e.hl:Destroy() end) end
end

local fovCircle = mkDraw("Circle", { Thickness = 1.5, NumSides = 64, Filled = false,
    Color = F.ESPColor, Transparency = 0.85, Visible = false })

local function espStep()
    if Cam ~= workspace.CurrentCamera then Cam = workspace.CurrentCamera end
    local vp = Cam.ViewportSize

    if fovCircle then
        fovCircle.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
        fovCircle.Radius = F.FOV
        fovCircle.Color = F.ESPColor
        fovCircle.Visible = F.ShowFOV and F.Enabled
    end

    local seen = {}
    if F.ESP then
        for _, m in ipairs(getEnemies()) do
            seen[m] = true
            local e = espFor(m)
            local hum = m:FindFirstChildOfClass("Humanoid")
            local cf, size = m:GetBoundingBox()
            local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
            local any = false
            for _, sx in ipairs({ -0.5, 0.5 }) do
                for _, sy in ipairs({ -0.5, 0.5 }) do
                    for _, sz in ipairs({ -0.5, 0.5 }) do
                        local wp = cf * Vector3.new(sx * size.X, sy * size.Y, sz * size.Z)
                        local sp, on = Cam:WorldToViewportPoint(wp)
                        if on and sp.Z > 0 then
                            any = true
                            minX = math.min(minX, sp.X); maxX = math.max(maxX, sp.X)
                            minY = math.min(minY, sp.Y); maxY = math.max(maxY, sp.Y)
                        end
                    end
                end
            end
            local dist = (cf.Position - Cam.CFrame.Position).Magnitude
            if any and dist <= F.ESPMaxDist then
                local w = math.max(maxX - minX, 2)
                local h = math.max(maxY - minY, 2)
                local x, y = minX, minY

                if e.box then
                    e.box.Visible = F.ESPBox
                    e.box.Size = Vector2.new(w, h)
                    e.box.Position = Vector2.new(x, y)
                    e.box.Color = F.ESPColor
                end
                if e.name then
                    e.name.Visible = F.ESPName
                    e.name.Text = m.Name .. (m:GetAttribute("IsBot") == true and " [BOT]" or "")
                    e.name.Position = Vector2.new(x + w * 0.5, y - 15)
                    e.name.Color = Color3.new(1, 1, 1)
                end
                if e.dist then
                    e.dist.Visible = F.ESPDist
                    e.dist.Text = string.format("%d m", math.floor(dist))
                    e.dist.Position = Vector2.new(x + w * 0.5, y + h + 3)
                    e.dist.Color = F.ESPColor
                end
                if e.hpBg and e.hpFg then
                    local show = F.ESPHealth and hum ~= nil
                    e.hpBg.Visible = show
                    e.hpFg.Visible = show
                    if show then
                        local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        local bh = h
                        e.hpBg.Size = Vector2.new(3, bh)
                        e.hpBg.Position = Vector2.new(x - 6, y)
                        e.hpFg.Size = Vector2.new(3, bh * frac)
                        e.hpFg.Position = Vector2.new(x - 6, y + bh * (1 - frac))
                        e.hpFg.Color = Color3.fromRGB(255, 40, 60):Lerp(Color3.fromRGB(0, 255, 120), frac)
                    end
                end
                if e.tracer then
                    e.tracer.Visible = F.ESPTracer
                    e.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                    e.tracer.To = Vector2.new(x + w * 0.5, y + h)
                    e.tracer.Color = F.ESPColor
                end
                if e.hl then
                    e.hl.Enabled = F.ESPChams
                    e.hl.FillColor = F.ESPColor
                    e.hl.OutlineColor = F.ESPColor
                end
            else
                espHide(e)
                if e.hl then e.hl.Enabled = false end
            end
        end
    end

    for m, e in pairs(Hub.ESP) do
        if not seen[m] or not m.Parent then
            espClear(e)
            Hub.ESP[m] = nil
        end
    end
end

table.insert(Hub.Conns, RunService.RenderStepped:Connect(function()
    pcall(espStep)
end))

-- ================= INPUT =================
table.insert(Hub.Conns, UIS.InputBegan:Connect(function(i, gp)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then F.MouseDown = true end
    if i.KeyCode == Enum.KeyCode.Equals and not gp then
        if gui.Enabled then
            gui.Enabled = false
        else
            setMinimized(false)   -- always restore full size when reopening
            gui.Enabled = true
        end
    end
end))
table.insert(Hub.Conns, UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then F.MouseDown = false end
end))

table.insert(Hub.Conns, LP.Idled:Connect(function()
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end))

-- ================= PAGES =================
local aimPage = makeTab("AIMBOT", 1)
local espPage = makeTab("ESP", 2)
local cfgPage = makeTab("CONFIG", 3)

addSection(aimPage, "AIMBOT")
addToggle(aimPage, "Enable Aimbot", false, function(v) F.Enabled = v end)
addDropdown(aimPage, "Trigger", { "On Fire", "Always", "Toggle" }, "On Fire", function(v) F.Trigger = v end)
addSlider(aimPage, "FOV Radius", 20, 800, 180, function(v) F.FOV = v end, " px")
addSlider(aimPage, "Smooth", 1, 100, 55, function(v) F.Smooth = v / 100 end, "%")
addDropdown(aimPage, "Aim Part", { "Head", "Torso", "Nearest" }, "Head", function(v) F.Part = v end)
addSlider(aimPage, "Max Distance", 50, 2000, 700, function(v) F.MaxDist = v end, " m")
addToggle(aimPage, "Visible Check", true, function(v) F.Visible = v end)
addToggle(aimPage, "Team Check", true, function(v) F.TeamCheck = v end)
addToggle(aimPage, "Show FOV Circle", true, function(v) F.ShowFOV = v end)
addToggle(aimPage, "Auto Shoot", false, function(v) F.AutoShoot = v end)
addSlider(aimPage, "Shoot Delay", 0.05, 1, 0.12, function(v) F.ShootDelay = v end, " s")
addLabel(aimPage, "> คลิกซ้ายค้าง = ล็อคเป้าอัตโนมัติ (ไม่ต้องกดปุ่ม)")

addSection(espPage, "ESP / WALLHACK")
addToggle(espPage, "Enable ESP", false, function(v) F.ESP = v end)
addToggle(espPage, "Chams (ทะลุกำแพง)", true, function(v) F.ESPChams = v end)
addToggle(espPage, "Box", true, function(v) F.ESPBox = v end)
addToggle(espPage, "Name + [BOT]", true, function(v) F.ESPName = v end)
addToggle(espPage, "Health Bar", true, function(v) F.ESPHealth = v end)
addToggle(espPage, "Distance", true, function(v) F.ESPDist = v end)
addToggle(espPage, "Tracer", true, function(v) F.ESPTracer = v end)
addSlider(espPage, "ESP Max Distance", 100, 3000, 900, function(v) F.ESPMaxDist = v end, " m")
addDropdown(espPage, "ESP Color", { "RED", "GREEN", "PURPLE", "CYAN", "WHITE", "ORANGE" }, "RED", function(v)
    local map = {
        RED = Color3.fromRGB(255, 30, 60),
        GREEN = Color3.fromRGB(0, 255, 120),
        PURPLE = Color3.fromRGB(180, 80, 255),
        CYAN = Color3.fromRGB(0, 220, 255),
        WHITE = Color3.fromRGB(255, 255, 255),
        ORANGE = Color3.fromRGB(255, 140, 0),
    }
    F.ESPColor = map[v] or Color3.fromRGB(255, 30, 60)
end)

addSection(cfgPage, "CONFIG")
addToggle(cfgPage, "Ignore Bots", false, function(v) F.IgnoreBots = v end)
addButton(cfgPage, "Reset Aim Settings", function()
    F.FOV = 180; F.Smooth = 0.55; F.MaxDist = 700; F.Part = "Head"
end)
addButton(cfgPage, "Unload VAIPERX", function() Hub.Stop() end)
addLabel(cfgPage, "> กดปุ่ม  =  เพื่อเปิด/ปิดเมนู")
addLabel(cfgPage, "> VAIPERX v2.1 // pixel edition")

-- ================= ANIM =================
local t0 = os.clock()
table.insert(Hub.Conns, RunService.Heartbeat:Connect(function()
    local t = ((os.clock() - t0) % 2.4) / 2.4
    pcall(function() grad.Offset = Vector2.new(-1 + t * 2, 0) end)
    pcall(function() glowStroke.Transparency = 0.55 + math.sin(os.clock() * 3) * 0.18 end)
    pcall(function() logoGlow.Transparency = 0.35 + math.sin(os.clock() * 4) * 0.3 end)
    pcall(function() wordGlow.TextTransparency = 0.55 + math.sin(os.clock() * 3) * 0.2 end)
    pcall(function()
        local n = 0
        for _ in pairs(Hub.ESP) do n = n + 1 end
        statusLbl.Text = string.format("VAIPERX // %s  |  TARGETS %d  |  FOV %d  |  %s",
            F.Enabled and "AIM ON" or "AIM OFF", n, math.floor(F.FOV), F.ESP and "ESP ON" or "ESP OFF")
    end)
end))

-- ================= STOP =================
function Hub.Stop()
    if not Hub.Running then return end
    Hub.Running = false
    pcall(function() RunService:UnbindFromRenderStep("VAIPERX_AIM") end)
    for _, c in ipairs(Hub.Conns) do pcall(function() c:Disconnect() end) end
    for m, e in pairs(Hub.ESP) do espClear(e) end
    Hub.ESP = {}
    if fovCircle then pcall(function() fovCircle:Remove() end) end
    pcall(function() gui:Destroy() end)
    if getgenv().VAIPERX == Hub then getgenv().VAIPERX = nil end
end

-- open
setMinimized(false)
pages["AIMBOT"].Visible = true
tabBtns["AIMBOT"].btn.TextColor3 = C.red
tabBtns["AIMBOT"].btn.BackgroundColor3 = C.panel2
tabBtns["AIMBOT"].st.Color = C.red

local vp = workspace.CurrentCamera.ViewportSize
if vp.X < 760 then
    local sc = mk("UIScale", { Scale = math.clamp(vp.X / 760, 0.55, 1) }, gui)
    Hub.Scale = sc
end

print("[VAIPERX] v2.1 loaded | aim @210 | logo ok | size " .. tostring(main.AbsoluteSize))
return "VAIPERX v2.1 OK"