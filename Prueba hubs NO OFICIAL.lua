-- ==========================================
-- CONFIGURACIÓN DEL LOADER (MODIFICABLE)
-- ==========================================
local FARM_URL   = "https://raw.githubusercontent.com/tommyontop792-png/TommyScriptOnTop/refs/heads/main/Farm%20Inf%20Scrolls%20.lua"
local KAITUN_URL = "https://raw.githubusercontent.com/tommyontop792-png/TommyScriptOnTop/refs/heads/main/Kaitun%20Levi%20Inf%20Scrolls" -- CAMBIA ESTE LINK por el de tu Kaitun
local Pvp_URL  = "https://raw.githubusercontent.com/tommyontop792-png/TommyScriptOnTop/refs/heads/main/Script%20pvp.lua" -- PEGA AQUI EL LINK del nuevo script (vacío = sigue "In progress")

-- Descarga y ejecuta un script remoto avisando si falla
local function RunRemote(name, url)
    local okGet, source = pcall(function()
        return game:HttpGet(url)
    end)
    if not okGet or type(source) ~= "string" or source == "" then
        warn("[Inf Scrolls] No se pudo descargar " .. name .. ": " .. tostring(source))
        return
    end
    local fn, compileErr = loadstring(source)
    if not fn then
        warn("[Inf Scrolls] Error de sintaxis en " .. name .. ": " .. tostring(compileErr))
        return
    end
    local okRun, runErr = pcall(fn)
    if not okRun then
        warn("[Inf Scrolls] Error al ejecutar " .. name .. ": " .. tostring(runErr))
    end
end

getgenv().LoaderConfig = {
    HubName = "Inf Scrolls",
    GameName = "Blox Fruits",

    Scripts = {
        {
            Name = "Farm",
            Desc = "Leveling & all-in-one",
            Action = function(lang)
                getgenv().Language = lang
                RunRemote("Farm", FARM_URL)
            end
        },
        {
            Name = "Kaitun Levis",
            Desc = "Auto Levis",
            Action = function(lang)
                getgenv().Language = lang
                RunRemote("Kaitun Levis", KAITUN_URL)
            end
        },
        {
            Name = "Pvp Script ",
            Desc = (NUEVO_URL == "HvH") and "In progress" or "Ready",
            InProgress = (NUEVO_URL == ""),
            Action = function(lang)
                getgenv().Language = lang
                RunRemote("Pvp Script", PVP_URL)
            end
        }
    }
}

-- ==========================================
-- SERVICIOS Y CREACIÓN DE LA GUI
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

if CoreGui:FindFirstChild("InfScrolls_ScriptLoader") then
    CoreGui.InfScrolls_ScriptLoader:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InfScrolls_ScriptLoader"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local function Round(obj, radius, strokeColor, strokeThick)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
    if strokeColor then
        local s = Instance.new("UIStroke")
        s.Color = strokeColor
        s.Thickness = strokeThick or 1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = obj
    end
end

-- Paleta oscura
local C = {
    Bg        = Color3.fromRGB(16, 17, 22),
    CardSel   = Color3.fromRGB(36, 38, 46),
    StrokeSel = Color3.fromRGB(68, 71, 84),
    InputBg   = Color3.fromRGB(10, 11, 15),
    LangBg    = Color3.fromRGB(12, 13, 18),
    LangSel   = Color3.fromRGB(48, 50, 58),
    Discord   = Color3.fromRGB(88, 101, 242),
    White     = Color3.fromRGB(245, 246, 250),
    Gray      = Color3.fromRGB(142, 146, 160),
    DarkText  = Color3.fromRGB(15, 16, 20)
}

-- Ventana principal
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 355, 0, 366)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = C.Bg
Main.ClipsDescendants = true
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Round(Main, 16, Color3.fromRGB(42, 44, 54), 1.2)

-- Escala automática para pantallas móviles pequeñas
local UIScale = Instance.new("UIScale")
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.Y < 430 then
    UIScale.Scale = math.clamp(cam.ViewportSize.Y / 430, 0.55, 1)
end
UIScale.Parent = Main

-- ==========================================
-- BANNER SUPERIOR (LOGO + BOTÓN CERRAR)
-- ==========================================
local Banner = Instance.new("Frame")
Banner.Size = UDim2.new(1, -24, 0, 74)
Banner.Position = UDim2.new(0, 12, 0, 12)
Banner.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
Banner.Parent = Main
Round(Banner, 12, Color3.fromRGB(48, 52, 66), 1)

local BannerGrad = Instance.new("UIGradient")
BannerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 13, 18)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(52, 56, 68)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 13, 18))
})
BannerGrad.Rotation = 15
BannerGrad.Parent = Banner

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, 0, 1, 0)
Logo.BackgroundTransparency = 1
Logo.Text = getgenv().LoaderConfig.HubName
Logo.TextColor3 = C.White
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 32
Logo.Parent = Banner

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -32, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
CloseBtn.BackgroundTransparency = 0.25
CloseBtn.Text = "×"
CloseBtn.TextColor3 = C.White
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 15
CloseBtn.Parent = Banner
Round(CloseBtn, 12, Color3.fromRGB(70, 74, 88), 1)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- ==========================================
-- TABS (Scripts / Progress)
-- ==========================================
local ScriptsPage = Instance.new("Frame")
ScriptsPage.Size = UDim2.new(1, 0, 1, 0)
ScriptsPage.BackgroundTransparency = 1
ScriptsPage.Parent = Main

local ProgressPage = Instance.new("Frame")
ProgressPage.Size = UDim2.new(1, 0, 1, 0)
ProgressPage.BackgroundTransparency = 1
ProgressPage.Visible = false
ProgressPage.Parent = Main

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -24, 0, 28)
TabBar.Position = UDim2.new(0, 12, 0, 94)
TabBar.BackgroundColor3 = C.LangBg
TabBar.Parent = Main
Round(TabBar, 9, Color3.fromRGB(32, 34, 42), 1)

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar
local TabPad = Instance.new("UIPadding")
TabPad.PaddingTop, TabPad.PaddingBottom = UDim.new(0, 3), UDim.new(0, 3)
TabPad.PaddingLeft, TabPad.PaddingRight = UDim.new(0, 3), UDim.new(0, 3)
TabPad.Parent = TabBar

local tabButtons = {}
local function ShowTab(name)
    ScriptsPage.Visible = (name == "Scripts")
    ProgressPage.Visible = (name == "Progress")
    for k, b in pairs(tabButtons) do
        local active = (k == name)
        b.BackgroundTransparency = active and 0 or 1
        b.TextColor3 = active and C.White or C.Gray
    end
end
for _, name in ipairs({ "Scripts", "Progress" }) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.5, -2, 1, 0)
    b.BackgroundColor3 = C.LangSel
    b.Text = name
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Parent = TabBar
    Round(b, 7)
    tabButtons[name] = b
    b.MouseButton1Click:Connect(function() ShowTab(name) end)
end
ShowTab("Scripts")

-- ==========================================
-- SELECTOR DE SCRIPT
-- ==========================================
local SelHeader = Instance.new("TextLabel")
SelHeader.Size = UDim2.new(0.5, 0, 0, 18)
SelHeader.Position = UDim2.new(0, 18, 0, 132)
SelHeader.BackgroundTransparency = 1
SelHeader.Text = "Select script"
SelHeader.TextColor3 = C.Gray
SelHeader.Font = Enum.Font.GothamMedium
SelHeader.TextSize = 11
SelHeader.TextXAlignment = Enum.TextXAlignment.Left
SelHeader.Parent = ScriptsPage

local GameHeader = Instance.new("TextLabel")
GameHeader.Size = UDim2.new(0.5, -18, 0, 18)
GameHeader.Position = UDim2.new(0.5, 0, 0, 132)
GameHeader.BackgroundTransparency = 1
GameHeader.Text = getgenv().LoaderConfig.GameName
GameHeader.TextColor3 = C.Gray
GameHeader.Font = Enum.Font.GothamMedium
GameHeader.TextSize = 11
GameHeader.TextXAlignment = Enum.TextXAlignment.Right
GameHeader.Parent = ScriptsPage

local ScriptList = Instance.new("ScrollingFrame")
ScriptList.Size = UDim2.new(1, -24, 0, 148)
ScriptList.Position = UDim2.new(0, 12, 0, 154)
ScriptList.BackgroundTransparency = 1
ScriptList.ScrollBarThickness = 2
ScriptList.ScrollBarImageColor3 = C.StrokeSel
ScriptList.BorderSizePixel = 0
ScriptList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScriptList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScriptList.Parent = ScriptsPage

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 4)
ListLayout.Parent = ScriptList

local selectedIndex = 1
local scriptButtons = {}

local function RefreshScripts()
    for i, item in ipairs(scriptButtons) do
        local isSel = (i == selectedIndex)
        TweenService:Create(item.Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = isSel and C.CardSel or C.Bg,
            BackgroundTransparency = isSel and 0 or 1
        }):Play()
        item.Stroke.Enabled = isSel
        item.Dot.Visible = isSel
    end
end

for i, sc in ipairs(getgenv().LoaderConfig.Scripts) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 44)
    btn.BackgroundColor3 = C.CardSel
    btn.BackgroundTransparency = (i == 1) and 0 or 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = ScriptList
    Round(btn, 10)

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.StrokeSel
    stroke.Thickness = 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Enabled = (i == 1)
    stroke.Parent = btn

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -42, 0, 18)
    title.Position = UDim2.new(0, 14, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = sc.Name
    title.TextColor3 = C.White
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = btn

    local desc = Instance.new("TextLabel")
    desc.Size = UDim2.new(1, -42, 0, 14)
    desc.Position = UDim2.new(0, 14, 0, 23)
    desc.BackgroundTransparency = 1
    desc.Text = sc.Desc
    desc.TextColor3 = C.Gray
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 11
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.Parent = btn

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 7, 0, 7)
    dot.Position = UDim2.new(1, -20, 0.5, 0)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.BackgroundColor3 = C.White
    dot.Visible = (i == 1)
    dot.Parent = btn
    Round(dot, 4)

    table.insert(scriptButtons, { Btn = btn, Stroke = stroke, Dot = dot })

    btn.MouseButton1Click:Connect(function()
        selectedIndex = i
        RefreshScripts()
    end)
end

-- ==========================================
-- PROGRESS (datos del jugador y de la sesion)
-- ==========================================
local ProgressBox = Instance.new("Frame")
ProgressBox.Size = UDim2.new(1, -24, 0, 214)
ProgressBox.Position = UDim2.new(0, 12, 0, 132)
ProgressBox.BackgroundColor3 = C.InputBg
ProgressBox.Parent = ProgressPage
Round(ProgressBox, 10, Color3.fromRGB(45, 48, 60), 1)

local ProgressLabel = Instance.new("TextLabel")
ProgressLabel.Size = UDim2.new(1, -24, 1, -20)
ProgressLabel.Position = UDim2.new(0, 12, 0, 10)
ProgressLabel.BackgroundTransparency = 1
ProgressLabel.TextColor3 = C.White
ProgressLabel.Font = Enum.Font.GothamMedium
ProgressLabel.TextSize = 12
ProgressLabel.TextXAlignment = Enum.TextXAlignment.Left
ProgressLabel.TextYAlignment = Enum.TextYAlignment.Top
ProgressLabel.Text = "..."
ProgressLabel.Parent = ProgressBox

local ProgressStart = os.time()
local ProgressBase = nil
local RunningName = "ninguno"

local function DataValue(name)
    local ok, v = pcall(function()
        return LocalPlayer.Data[name].Value
    end)
    return ok and tonumber(v) or nil
end

local function Fmt(n)
    if not n then return "?" end
    local str = tostring(math.floor(n))
    return (str:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function Gain(now, base)
    if not now or not base then return "" end
    local d = now - base
    return (d >= 0 and "  (+" or "  (") .. Fmt(d) .. ")"
end

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local lvl, beli, frag = DataValue("Level"), DataValue("Beli"), DataValue("Fragments")
            ProgressBase = ProgressBase or { Beli = beli, Frag = frag, Lvl = lvl }
            local secs = os.time() - ProgressStart
            ProgressLabel.Text = table.concat({
                string.format("Sesion: %02d:%02d:%02d", math.floor(secs / 3600), math.floor(secs / 60) % 60, secs % 60),
                "Script activo: " .. RunningName,
                "",
                "Nivel: " .. Fmt(lvl) .. Gain(lvl, ProgressBase.Lvl),
                "Beli: " .. Fmt(beli) .. Gain(beli, ProgressBase.Beli),
                "Fragmentos: " .. Fmt(frag) .. Gain(frag, ProgressBase.Frag),
            }, "\n")
        end)
        task.wait(2)
    end
end)

-- ==========================================
-- BOTÓN LAUNCH (EJECUTA EL SCRIPT Y QUITA LA GUI)
-- ==========================================
local LaunchBtn = Instance.new("TextButton")
LaunchBtn.Size = UDim2.new(1, -24, 0, 40)
LaunchBtn.Position = UDim2.new(0, 12, 0, 312)
LaunchBtn.BackgroundColor3 = C.White
LaunchBtn.Text = "Launch"
LaunchBtn.TextColor3 = C.DarkText
LaunchBtn.Font = Enum.Font.GothamBold
LaunchBtn.TextSize = 14
LaunchBtn.Parent = ScriptsPage
Round(LaunchBtn, 10)

local launched = false
LaunchBtn.MouseButton1Click:Connect(function()
    if launched then return end
    local chosen = getgenv().LoaderConfig.Scripts[selectedIndex]
    if not chosen then return end
    if chosen.InProgress then
        LaunchBtn.Text = "In progress..."
        task.wait(1.3)
        if not launched then LaunchBtn.Text = "Launch" end
        return
    end

    launched = true
    RunningName = chosen.Name
    LaunchBtn.Text = "Running: " .. chosen.Name
    LaunchBtn.BackgroundColor3 = C.CardSel
    LaunchBtn.TextColor3 = C.Gray

    ShowTab("Progress")
    if chosen.Action then
        task.spawn(chosen.Action, "Auto")
    end
end)
