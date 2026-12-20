-- DH Z Inf Range (Sin Gravity Insta TP)

-- ===== CONFIG =====
local CONFIG = {
    MenuKey = Enum.KeyCode.G,
    ReturnPos = nil,
    EscapeRange = 2000,
    SpotGap = 100000,
}

-- ===== SERVICES =====
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- ===== STATE =====
local SWORD = "Dragonheart"
local CAFE = Vector3.new(-342.9, 73.3, 297.4)
local CAST_TIME, SETTLE_TIME = 1.2, 2

local genv = getgenv and getgenv() or _G
if genv.__GZRepro then genv.__GZRepro() end
while not Players.LocalPlayer do task.wait() end
local player = Players.LocalPlayer
local conns, collideSaved, recent = {}, {}, {}
local running, busy, moving = false, false, false
local goingBack, wantBack = false, false
local phase
local notice, noticeUntil = "", 0
local pinConn, float
local home, aimSelf, dropAt
local aimUntil = 0
local castAt
local refresh, goBack

-- ===== UTILITIES =====
local function notify(text)
    notice, noticeUntil = text, os.clock() + 3
end
local function connect(signal, fn)
    local conn = signal:Connect(function(...)
        local ok, err = pcall(fn, ...)
        if not ok then warn("[DH Z] " .. tostring(err)) end
    end)
    conns[#conns + 1] = conn
    return conn
end
local function myParts()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then return char, hum, hrp end
end
local function findTool(name)
    local char, backpack = player.Character, player:FindFirstChildOfClass("Backpack")
    return char and char:FindFirstChild(name) or backpack and backpack:FindFirstChild(name)
end
local function equip(name)
    local char, hum = myParts()
    local tool = findTool(name)
    if not char or not tool then return false end
    if tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
    return tool.Parent == char
end
local function tapKey(key, hold)
    local ok = pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        if hold then task.wait(hold) end
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
    if not ok and keypress and keyrelease then
        local code = string.byte(key.Name)
        keypress(code)
        task.wait(hold or 0.02)
        keyrelease(code)
    end
end
local function cooldown(attribute, lag)
    local char = player.Character
    local ends = char and char:GetAttribute(attribute)
    return type(ends) == "number" and math.max(0, ends + lag - workspace:GetServerTimeNow()) or 0
end
local function zCooldown() return cooldown("ZSwordCooldown", 0.75) end
local function inSecondSea()
    if game.PlaceId == 4442272183 then return true end
    for _, parent in ipairs({ workspace:FindFirstChild("Map") or false, ReplicatedStorage:FindFirstChild("MapStash") or false }) do
        if parent and parent:FindFirstChild("Dressrosa") then return true end
    end
    return false
end
local function returnTarget()
    return CONFIG.ReturnPos or inSecondSea() and CAFE or home
end

-- ===== AIM =====
local function hookMouse()
    if genv.__GZMouseHook then return end
    local module = require(ReplicatedStorage:WaitForChild("Mouse", 10))
    local lock = setreadonly or function() end
    local mt = (getrawmetatable or getmetatable)(module)
    if mt then lock(mt, false) else mt = {} setmetatable(module, mt) end
    local real = rawget(module, "Hit")
    local oldIndex, oldNewindex = mt.__index, mt.__newindex
    mt.__index = function(self, key)
        if key == "Hit" then
            local pos = genv.__GZAim and genv.__GZAim()
            if pos then return CFrame.new(pos) end
            if real ~= nil then return real end
        end
        if type(oldIndex) == "function" then return oldIndex(self, key) end
        return oldIndex and oldIndex[key]
    end
    mt.__newindex = function(self, key, value)
        if key == "Hit" and (real ~= nil or not oldNewindex) then real = value return end
        if type(oldNewindex) == "function" then return oldNewindex(self, key, value) end
        rawset(oldNewindex or self, key, value)
    end
    rawset(module, "Hit", nil)
    lock(mt, true)
    genv.__GZMouseHook = true
end
genv.__GZAim = function()
    return dropAt or os.clock() < aimUntil and aimSelf or nil
end

-- ===== POSITION / PIN =====
local function setNoclip(on)
    if on then
        local char = player.Character
        for _, part in ipairs(char and char:GetDescendants() or {}) do
            if part:IsA("BasePart") and part.CanCollide then
                collideSaved[part] = true
                part.CanCollide = false
            end
        end
    else
        for part in pairs(collideSaved) do part.CanCollide = true end
        table.clear(collideSaved)
    end
end
local function stopPin()
    if pinConn then pinConn:Disconnect() pinConn = nil end
end
local function releasePin()
    stopPin()
    if float then float:Destroy() float = nil end
    setNoclip(false)
end
local function startPin(cf)
    local _, _, hrp = myParts()
    if not hrp then return end
    releasePin()
    float = Instance.new("BodyVelocity")
    float.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    float.P = 1e4
    float.Velocity = Vector3.zero
    float.Parent = hrp
    pinConn = RunService.Heartbeat:Connect(function()
        local _, _, root = myParts()
        if not root then return end
        if root ~= hrp then releasePin() return end
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        setNoclip(true)
    end)
end

local function settle()
    local _, _, hrp = myParts()
    if not hrp then return false end
    aimSelf = hrp.Position
    startPin(CFrame.new(aimSelf))
    return myParts() ~= nil
end
local function idle()
    busy, moving, goingBack, phase = false, false, false, nil
    refresh()
    if wantBack then wantBack = false goBack() end
end
local function stop()
    running = false
    aimUntil = 0
    refresh()
end
local function run(fn)
    busy = true
    refresh()
    task.spawn(function()
        local ok, err = pcall(fn)
        if not ok then
            stop()
            notify("Error, see console")
            warn("[DH Z] " .. tostring(err))
        end
        idle()
    end)
end

function goBack()
    if busy then
        wantBack = not goingBack
        return
    end
    stop()
    goingBack = true
    run(function()
        releasePin()
        notify("Released")
    end)
end
local function changePosition()
    if busy or not pinConn then return end
    run(function()
        settle()
        notify("Position updated")
    end)
end

-- ===== CASTING =====
local function castLoop()
    local function ready() return myParts() and (pinConn or moving) end
    while running do
        while running and (moving or zCooldown() > 0) do
            if not ready() then stop() return end
            task.wait()
        end
        castAt = nil
        while running and not moving and not castAt do
            if not ready() then stop() return end
            if not findTool(SWORD) then stop() notify("Dragonheart not found") return end
            if not myParts():FindFirstChild(SWORD) then equip(SWORD) task.wait(0.15) end
            if moving or not running then break end
            aimUntil = os.clock() + 3
            tapKey(Enum.KeyCode.Z)
            local nextTap = os.clock() + 0.15
            repeat
                task.wait()
                if zCooldown() > 1.5 then castAt = os.clock() end
            until castAt or os.clock() >= nextTap
        end
        while running and castAt and os.clock() - castAt < SETTLE_TIME do task.wait() end
    end
end
local function start()
    local _, _, hrp = myParts()
    if not hrp then notify("Spawn first") return end
    if not findTool(SWORD) then notify("Dragonheart not found") return end
    local ok, err = pcall(hookMouse)
    if not ok then
        notify("Executor not supported")
        warn("[DH Z] " .. tostring(err))
        return
    end
    if not pinConn then home = hrp.Position end
    running = true
    run(function()
        if not pinConn and not settle() then
            stop()
            return
        end
        equip(SWORD)
        task.wait(0.15)
        task.spawn(castLoop)
    end)
end

-- ===== GUI =====
local INK = Color3.fromRGB(17, 19, 23)
local TEXT = Color3.fromRGB(244, 245, 247)
local TEXT_DIM = Color3.fromRGB(208, 211, 217)
local WHITE = Color3.new(1, 1, 1)
local EMBER = Color3.fromRGB(226, 104, 52)
local EASE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function make(class, parent, props)
    local inst = Instance.new(class)
    for key, value in pairs(props) do inst[key] = value end
    inst.Parent = parent
    return inst
end
local function tween(inst, goal) TweenService:Create(inst, EASE, goal):Play() end
local function round(inst, radius) make("UICorner", inst, { CornerRadius = UDim.new(0, radius) }) end
local function fade(...)
    local keys, a = {}, { ... }
    for i = 1, #a, 2 do keys[#keys + 1] = NumberSequenceKeypoint.new(a[i], a[i + 1]) end
    return NumberSequence.new(keys)
end
local function glass(inst, radius, sheen)
    round(inst, radius)
    local shine = make("Frame", inst, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 })
    round(shine, radius)
    make("UIGradient", shine, { Rotation = 90, Transparency = fade(0, sheen, 0.55, 1, 1, 1) })
    local rim = make("UIStroke", inst, { Color = WHITE, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    make("UIGradient", rim, { Rotation = 50, Transparency = fade(0, 0.35, 0.4, 0.88, 0.65, 0.88, 1, 0.55) })
end

local gui = Instance.new("ScreenGui")
gui.Name = "DHZInfRange"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local panel = make("Frame", gui, {
    Size = UDim2.fromOffset(264, 200), Position = UDim2.new(0, 20, 0.4, 0),
    BackgroundColor3 = INK, BackgroundTransparency = 0.26, BorderSizePixel = 0, Active = true,
})
glass(panel, 24, 0.86)

local btn = make("TextButton", panel, { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Text = "" })
local function label(y, height, size, font, color, text)
    return make("TextLabel", btn, {
        Position = UDim2.fromOffset(16, y), Size = UDim2.new(1, -112, 0, height), BackgroundTransparency = 1,
        Font = font, TextSize = size, TextColor3 = color, Text = text, TextXAlignment = Enum.TextXAlignment.Left,
    })
end
label(12, 20, 17, Enum.Font.BuilderSansMedium, TEXT, "DH Z Inf Range")
local status = label(32, 16, 14, Enum.Font.BuilderSans, TEXT_DIM, "Off")

local minimizeBtn = make("TextButton", panel, {
    Position = UDim2.new(1, -92, 0, 20), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "", ZIndex = 2,
})
round(make("Frame", minimizeBtn, {
    Position = UDim2.fromOffset(6, 11), Size = UDim2.fromOffset(12, 2), BackgroundColor3 = TEXT_DIM, BorderSizePixel = 0,
}), 1)

local switch = make("Frame", btn, {
    Position = UDim2.new(1, -60, 0, 20), Size = UDim2.fromOffset(44, 24),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, BorderSizePixel = 0,
})
glass(switch, 12, 0.9)
local knob = make("Frame", switch, {
    Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = TEXT, BorderSizePixel = 0,
})
round(knob, 10)

local track = make("Frame", panel, {
    Position = UDim2.fromOffset(16, 60), Size = UDim2.new(1, -32, 0, 4),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.84, BorderSizePixel = 0,
})
round(track, 2)
local fill = make("Frame", track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = EMBER, BorderSizePixel = 0 })
round(fill, 2)

local function positionText(align, color, text)
    return make("TextLabel", panel, {
        Position = UDim2.fromOffset(16, 72), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSans, TextSize = 13, TextColor3 = color, Text = text, TextXAlignment = align,
    })
end
positionText(Enum.TextXAlignment.Left, TEXT_DIM, "Position")
local position = positionText(Enum.TextXAlignment.Right, TEXT, "")

local function button(y, text, onClick)
    local b = make("TextButton", panel, {
        Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 40), AutoButtonColor = false,
        BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, BorderSizePixel = 0,
        Font = Enum.Font.BuilderSansMedium, TextSize = 15, TextColor3 = TEXT, Text = text,
    })
    glass(b, 12, 0.92)
    connect(b.Activated, onClick)
    connect(b:GetPropertyChangedSignal("GuiState"), function()
        local state = b.GuiState
        tween(b, { BackgroundTransparency = state == Enum.GuiState.Press and 0.72 or state == Enum.GuiState.Hover and 0.8 or 0.88 })
    end)
    return b
end
local moveBtn = button(100, "Change position", changePosition)
local backBtn = button(148, "Teleport back", goBack)

local icon = make("TextButton", gui, {
    Size = UDim2.fromOffset(56, 56), BackgroundColor3 = INK, BackgroundTransparency = 0.26, BorderSizePixel = 0,
    AutoButtonColor = false, Text = "", Visible = false,
})
glass(icon, 18, 0.8)
local sword = make("Frame", icon, {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 40),
    BackgroundTransparency = 1, Rotation = 45,
})
local swordParts = {}
local function swordPart(x, y, width, height, radius)
    local part = make("Frame", sword, {
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height), BackgroundColor3 = TEXT, BorderSizePixel = 0,
    })
    round(part, radius)
    swordParts[#swordParts + 1] = part
    return part
end
make("UIGradient", swordPart(7, 0, 6, 25, 3), { Color = ColorSequence.new(WHITE, Color3.fromRGB(170, 174, 182)) })
swordPart(2, 26, 16, 4, 2)
swordPart(8, 31, 4, 9, 2)

local panelScale, iconScale = make("UIScale", panel, {}), make("UIScale", icon, {})
local function setMinimized(minimized)
    local from, to = minimized and panel or icon, minimized and icon or panel
    local scale = minimized and iconScale or panelScale
    to.Position = from.Position
    from.Visible, to.Visible = false, true
    scale.Scale = 0.85
    tween(scale, { Scale = 1 })
end
connect(minimizeBtn.Activated, function() setMinimized(true) end)

function refresh()
    for _, part in ipairs(swordParts) do tween(part, { BackgroundColor3 = running and EMBER or TEXT }) end
    tween(switch, { BackgroundColor3 = running and EMBER or WHITE, BackgroundTransparency = running and 0.1 or 0.82 })
    tween(knob, { Position = UDim2.fromOffset(running and 22 or 2, 2) })
    backBtn.Text = not CONFIG.ReturnPos and inSecondSea() and "Teleport to cafe" or "Teleport back"
    backBtn.TextTransparency = busy and 0.45 or 0
end

local cdFull
connect(RunService.Heartbeat, function()
    local text, progress = "Off", 0
    if os.clock() < noticeUntil then
        text = notice
    elseif busy then
        text = phase or "Getting ready"
    elseif running then
        local left = zCooldown()
        if left <= 0 or (castAt and os.clock() - castAt < SETTLE_TIME) then
            text, cdFull = "Casting Z", nil
        else
            cdFull = cdFull or left
            text, progress = string.format("Z ready in %.1f s", left), math.clamp(1 - left / cdFull, 0, 1)
        end
    elseif pinConn then
        text = "Paused in the air"
    end
    status.Text = text
    local _, _, hrp = myParts()
    if hrp and not (pinConn and (hrp.Position - aimSelf).Magnitude > 50) then
        local at = hrp.Position
        position.Text = string.format("%.0f, %.0f, %.0f", at.X, at.Y, at.Z)
    end
    moveBtn.TextTransparency = (busy or not pinConn) and 0.45 or 0
    fill.Size = UDim2.fromScale(progress, 1)
end)

local function toggle()
    if running then stop() elseif not busy then start() end
end
local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function dragOrClick(handle, target, onClick)
    local dragStart, startPos, dragged = nil, nil, false
    connect(handle.InputBegan, function(input)
        if isPress(input) then dragStart, startPos, dragged = input.Position, target.Position, false end
    end)
    connect(UserInputService.InputChanged, function(input)
        if not dragStart then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then dragged = true end
        if dragged then
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if isPress(input) then dragStart = nil end
    end)
    connect(handle.Activated, function()
        if dragged then dragged = false return end
        onClick()
    end)
end
dragOrClick(btn, panel, toggle)
dragOrClick(icon, icon, function() setMinimized(false) end)
connect(player.CharacterAdded, refresh)
connect(UserInputService.InputBegan, function(input, typing)
    if not typing and input.KeyCode == CONFIG.MenuKey then setMinimized(panel.Visible) end
end)

-- ===== INIT =====
genv.__GZRepro = function()
    stop()
    for _, conn in ipairs(conns) do conn:Disconnect() end
    gui:Destroy()
    genv.__GZRepro, genv.__GZAim = nil, nil
    task.spawn(function()
        while busy do task.wait() end
        if pinConn then goBack() end
    end)
end
refresh()
print(string.format("[DH Z Inf Range] loaded | menu: %s | escape range: %d | spot gap: %d",
    CONFIG.MenuKey.Name, CONFIG.EscapeRange, CONFIG.SpotGap))
