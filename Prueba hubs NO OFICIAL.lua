local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Colores
local ACCENT = Color3.fromRGB(0, 145, 255)
local BG = Color3.fromRGB(16, 16, 20)
local SIDEBAR = Color3.fromRGB(20, 20, 25)
local CARD = Color3.fromRGB(28, 28, 34)

-- ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CleanHubUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Fondo
local bg = Instance.new("Frame")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bg.BackgroundTransparency = 1
bg.Parent = screenGui

-- Panel principal
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 680, 0, 460)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.BackgroundTransparency = 1
main.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(45, 45, 55)
mainStroke.Thickness = 1
mainStroke.Transparency = 0.35
mainStroke.Parent = main

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 14)
headerCorner.Parent = header

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0, 16)
headerFix.Position = UDim2.new(0, 0, 1, -16)
headerFix.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 250, 1, 0)
title.Position = UDim2.new(0, 18, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub  ·  v1.0"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- Botones de control
local function createControlBtn(text, xOffset, hoverColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 32, 0, 32)
	btn.Position = UDim2.new(1, xOffset, 0.5, 0)
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(200, 200, 210)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.AutoButtonColor = false
	btn.Parent = header

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {
			BackgroundColor3 = hoverColor or Color3.fromRGB(50, 50, 60)
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(35, 35, 42)
		}):Play()
	end)

	return btn
end

local minimizeBtn = createControlBtn("−", -52)
local closeBtn = createControlBtn("✕", -14, Color3.fromRGB(220, 60, 60))

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 155, 1, -48)
sidebar.Position = UDim2.new(0, 0, 0, 48)
sidebar.BackgroundColor3 = SIDEBAR
sidebar.BorderSizePixel = 0
sidebar.Parent = main

-- Solo las tabs que pediste dejar
local categories = {
	{Name = "Main", Icon = "⌂"},
	{Name = "Combat", Icon = "⚔"},
	{Name = "Farm", Icon = "⛏"},
	{Name = "Visuals", Icon = "👁"},
	{Name = "Misc", Icon = "⚙"},
	{Name = "Settings", Icon = "☰"},
}

local contentPages = {}
local tabButtons = {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -165, 1, -60)
	page.Position = UDim2.new(0, 165, 0, 55)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 100)
	page.CanvasSize = UDim2.new(0, 0, 0, 450)
	page.Visible = false
	page.Parent = main
	contentPages[name] = page
	return page
end

for _, cat in ipairs(categories) do
	createPage(cat.Name)
end
contentPages["Main"].Visible = true

for i, cat in ipairs(categories) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 36)
	btn.Position = UDim2.new(0, 6, 0, 10 + (i-1) * 42)
	btn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
	btn.Text = "  " .. cat.Icon .. "   " .. cat.Name
	btn.TextColor3 = Color3.fromRGB(160, 160, 175)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 14
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.Parent = sidebar

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	tabButtons[cat.Name] = btn

	btn.MouseButton1Click:Connect(function()
		for name, b in pairs(tabButtons) do
			b.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
			b.TextColor3 = Color3.fromRGB(160, 160, 175)
			contentPages[name].Visible = false
		end
		btn.BackgroundColor3 = Color3.fromRGB(35, 38, 52)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		contentPages[cat.Name].Visible = true
	end)
end

-- Seleccionar Main por defecto
tabButtons["Main"].BackgroundColor3 = Color3.fromRGB(35, 38, 52)
tabButtons["Main"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- Funciones para crear elementos
local function createSection(page, text, y)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 0, 28)
	label.Position = UDim2.new(0, 12, 0, y)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(140, 140, 160)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = page
	return y + 32
end

local function createToggle(page, name, y, default)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -24, 0, 38)
	frame.Position = UDim2.new(0, 12, 0, y)
	frame.BackgroundColor3 = CARD
	frame.BorderSizePixel = 0
	frame.Parent = page

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 9)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -70, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextColor3 = Color3.fromRGB(230, 230, 240)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame

	local toggle = Instance.new("TextButton")
	toggle.Size = UDim2.new(0, 44, 0, 24)
	toggle.Position = UDim2.new(1, -14, 0.5, 0)
	toggle.AnchorPoint = Vector2.new(1, 0.5)
	toggle.BackgroundColor3 = default and ACCENT or Color3.fromRGB(55, 55, 65)
	toggle.Text = ""
	toggle.AutoButtonColor = false
	toggle.Parent = frame

	local tCorner = Instance.new("UICorner")
	tCorner.CornerRadius = UDim.new(1, 0)
	tCorner.Parent = toggle

	local circle = Instance.new("Frame")
	circle.Size = UDim2.new(0, 18, 0, 18)
	circle.Position = default and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
	circle.AnchorPoint = Vector2.new(0, 0.5)
	circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	circle.BorderSizePixel = 0
	circle.Parent = toggle

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(1, 0)
	cCorner.Parent = circle

	local isOn = default
	toggle.MouseButton1Click:Connect(function()
		isOn = not isOn
		local goalPos = isOn and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local goalColor = isOn and ACCENT or Color3.fromRGB(55, 55, 65)
		TweenService:Create(circle, TweenInfo.new(0.18), {Position = goalPos}):Play()
		TweenService:Create(toggle, TweenInfo.new(0.18), {BackgroundColor3 = goalColor}):Play()
	end)

	return y + 46
end

-- Contenido de ejemplo (puedes editarlo)
local y = 8
y = createSection(contentPages["Main"], "GENERAL", y)
y = createToggle(contentPages["Main"], "Opción 1", y, false)
y = createToggle(contentPages["Main"], "Opción 2", y, true)

y = 8
y = createSection(contentPages["Combat"], "COMBAT", y)
y = createToggle(contentPages["Combat"], "Auto Attack", y, false)

y = 8
y = createSection(contentPages["Farm"], "FARM", y)
y = createToggle(contentPages["Farm"], "Auto Farm", y, false)

y = 8
y = createSection(contentPages["Visuals"], "VISUALS", y)
y = createToggle(contentPages["Visuals"], "Efectos", y, false)

y = 8
y = createSection(contentPages["Misc"], "MISC", y)
y = createToggle(contentPages["Misc"], "Opción Extra", y, false)

y = 8
y = createSection(contentPages["Settings"], "SETTINGS", y)
y = createToggle(contentPages["Settings"], "Guardar Config", y, true)

-- Drag
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

header.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Animaciones
local function openUI()
	TweenService:Create(bg, TweenInfo.new(0.35), {BackgroundTransparency = 0.4}):Play()
	main.Size = UDim2.new(0, 40, 0, 40)
	main.BackgroundTransparency = 1
	TweenService:Create(main, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 680, 0, 460),
		BackgroundTransparency = 0
	}):Play()
end

local function closeUI()
	local t = TweenService:Create(main, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 40, 0, 40),
		BackgroundTransparency = 1
	})
	t:Play()
	TweenService:Create(bg, TweenInfo.new(0.28), {BackgroundTransparency = 1}):Play()
	t.Completed:Connect(function()
		screenGui:Destroy()
	end)
end

closeBtn.MouseButton1Click:Connect(closeUI)

openUI()
ñ
